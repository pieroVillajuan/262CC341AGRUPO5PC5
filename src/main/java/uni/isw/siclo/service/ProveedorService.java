package uni.isw.siclo.service;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uni.isw.siclo.dto.ProveedorRequest;
import uni.isw.siclo.dto.ProveedorResponse;
import uni.isw.siclo.exception.ConflictoException;
import uni.isw.siclo.exception.RecursoNoEncontradoException;
import uni.isw.siclo.exception.ReglaNegocioException;
import uni.isw.siclo.mapper.ProveedorMapper;
import uni.isw.siclo.model.CarteraProveedores;
import uni.isw.siclo.model.Proveedor;
import uni.isw.siclo.repository.CarteraProveedoresRepository;
import uni.isw.siclo.repository.ProveedorRepository;

@Service
public class ProveedorService {

    private final ProveedorRepository proveedorRepository;
    private final CarteraProveedoresRepository carteraRepository;
    private final ProveedorMapper mapper;

    @Autowired
    public ProveedorService(ProveedorRepository proveedorRepository,
                            CarteraProveedoresRepository carteraRepository,
                            ProveedorMapper mapper) {
        this.proveedorRepository = proveedorRepository;
        this.carteraRepository = carteraRepository;
        this.mapper = mapper;
    }

    @Transactional
    public ProveedorResponse registrar(ProveedorRequest request) {
        String ruc = request.getRuc().trim();
        // el RUC no se puede repetir
        if (proveedorRepository.existsByRuc(ruc)) {
            throw new ConflictoException("Ya existe un proveedor registrado con el RUC " + ruc);
        }
        CarteraProveedores cartera = carteraRepository.findFirstByOrderById()
                .orElseThrow(() -> new ReglaNegocioException("No existe la cartera de proveedores"));

        Proveedor nuevo = mapper.aEntidad(request);
        nuevo.setCartera(cartera);
        return mapper.aResponse(proveedorRepository.save(nuevo));
    }

    @Transactional(readOnly = true)
    public List<ProveedorResponse> buscar(String texto) {
        String t = texto == null ? "" : texto.trim();
        return mapper.aResponseLista(proveedorRepository.buscar(t));
    }

    @Transactional(readOnly = true)
    public ProveedorResponse obtener(Long id) {
        Proveedor p = proveedorRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("No existe el proveedor con id " + id));
        return mapper.aResponse(p);
    }
}
