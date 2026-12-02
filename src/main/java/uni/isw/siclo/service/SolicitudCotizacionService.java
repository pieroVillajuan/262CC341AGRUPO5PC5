package uni.isw.siclo.service;

import java.util.HashSet;
import java.util.List;
import java.util.Set;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uni.isw.siclo.dto.ProductoResponse;
import uni.isw.siclo.dto.SolicitudCotizacionRequest;
import uni.isw.siclo.dto.SolicitudCotizacionResponse;
import uni.isw.siclo.dto.SolicitudItemRequest;
import uni.isw.siclo.exception.RecursoNoEncontradoException;
import uni.isw.siclo.exception.ReglaNegocioException;
import uni.isw.siclo.mapper.SolicitudCotizacionMapper;
import uni.isw.siclo.model.Empleado;
import uni.isw.siclo.model.ItemSolicitud;
import uni.isw.siclo.model.Producto;
import uni.isw.siclo.model.Proveedor;
import uni.isw.siclo.model.SolicitudCotizacion;
import uni.isw.siclo.repository.EmpleadoRepository;
import uni.isw.siclo.repository.ProductoRepository;
import uni.isw.siclo.repository.ProveedorRepository;
import uni.isw.siclo.repository.SolicitudCotizacionRepository;

@Service
public class SolicitudCotizacionService {

    private static final String CARGO_JEFE = "JEFE_LOGISTICA";
    private static final int PRIMER_NUMERO = 1201;

    private final SolicitudCotizacionRepository solicitudRepository;
    private final ProveedorRepository proveedorRepository;
    private final ProductoRepository productoRepository;
    private final EmpleadoRepository empleadoRepository;
    private final SolicitudCotizacionMapper mapper;

    @Autowired
    public SolicitudCotizacionService(SolicitudCotizacionRepository solicitudRepository,
                                      ProveedorRepository proveedorRepository,
                                      ProductoRepository productoRepository,
                                      EmpleadoRepository empleadoRepository,
                                      SolicitudCotizacionMapper mapper) {
        this.solicitudRepository = solicitudRepository;
        this.proveedorRepository = proveedorRepository;
        this.productoRepository = productoRepository;
        this.empleadoRepository = empleadoRepository;
        this.mapper = mapper;
    }

    @Transactional
    public SolicitudCotizacionResponse crear(SolicitudCotizacionRequest request) {
        // la fecha limite no puede ser antes de la fecha de emision
        if (request.getFechaLimite().isBefore(request.getFecha())) {
            throw new ReglaNegocioException("La fecha límite no puede ser anterior a la fecha de la solicitud");
        }

        Empleado jefe = buscarJefe(request.getIdJefeLogistica());

        Set<Long> idsUnicos = new HashSet<>(request.getIdsProveedores());
        List<Proveedor> proveedores = proveedorRepository.findAllById(idsUnicos);
        if (proveedores.size() != idsUnicos.size()) {
            throw new RecursoNoEncontradoException("Alguno de los proveedores indicados no existe");
        }
        for (Proveedor p : proveedores) {
            if (!"ACTIVO".equals(p.getEstado())) {
                throw new ReglaNegocioException("El proveedor " + p.getRazonSocial() + " está inactivo");
            }
        }

        SolicitudCotizacion solicitud = new SolicitudCotizacion();
        solicitud.setNro(generarNumero());
        solicitud.setFecha(request.getFecha());
        solicitud.setFechaLimite(request.getFechaLimite());
        solicitud.setJefeLogistica(jefe);
        solicitud.getProveedores().addAll(proveedores);

        Set<Long> productosUsados = new HashSet<>();
        for (SolicitudItemRequest it : request.getItems()) {
            if (!productosUsados.add(it.getIdProducto())) {
                throw new ReglaNegocioException("El producto con id " + it.getIdProducto() + " está repetido en el detalle");
            }
            Producto producto = productoRepository.findById(it.getIdProducto())
                    .orElseThrow(() -> new RecursoNoEncontradoException("No existe el producto con id " + it.getIdProducto()));
            ItemSolicitud item = new ItemSolicitud();
            item.setProducto(producto);
            item.setCantidad(it.getCantidad());
            item.setDescripcion(producto.getNombre());
            solicitud.agregarItem(item);
        }

        // con un solo save se guardan tambien los items y los proveedores
        return mapper.aResponse(solicitudRepository.save(solicitud));
    }

    @Transactional(readOnly = true)
    public List<SolicitudCotizacionResponse> listar() {
        return solicitudRepository.findAllByOrderByIdDesc().stream().map(s -> mapper.aResponse(s)).toList();
    }

    @Transactional(readOnly = true)
    public SolicitudCotizacionResponse obtener(Long id) {
        SolicitudCotizacion s = solicitudRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("No existe la solicitud con id " + id));
        return mapper.aResponse(s);
    }

    @Transactional(readOnly = true)
    public List<ProductoResponse> listarProductos() {
        return productoRepository.findAllByOrderByCodigo().stream().map(p -> mapper.aProductoResponse(p)).toList();
    }

    private Empleado buscarJefe(Long idJefe) {
        if (idJefe == null) {
            return empleadoRepository.findFirstByCargoOrderById(CARGO_JEFE)
                    .orElseThrow(() -> new ReglaNegocioException("No hay un jefe de logística registrado"));
        }
        return empleadoRepository.findByIdAndCargo(idJefe, CARGO_JEFE)
                .orElseThrow(() -> new RecursoNoEncontradoException("El empleado " + idJefe + " no es jefe de logística"));
    }

    private String generarNumero() {
        long numero = solicitudRepository.count() + PRIMER_NUMERO;
        return String.format("SC-%06d", numero);
    }
}
