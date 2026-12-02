package uni.isw.siclo.mapper;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import uni.isw.siclo.dto.ProductoResponse;
import uni.isw.siclo.dto.SolicitudCotizacionResponse;
import uni.isw.siclo.dto.SolicitudItemResponse;
import uni.isw.siclo.model.ItemSolicitud;
import uni.isw.siclo.model.Producto;
import uni.isw.siclo.model.SolicitudCotizacion;

@Component
public class SolicitudCotizacionMapper {

    private final ProveedorMapper proveedorMapper;

    @Autowired
    public SolicitudCotizacionMapper(ProveedorMapper proveedorMapper) {
        this.proveedorMapper = proveedorMapper;
    }

    public SolicitudCotizacionResponse aResponse(SolicitudCotizacion s) {
        List<SolicitudItemResponse> items = s.getItems().stream().map(this::aItemResponse).toList();
        return SolicitudCotizacionResponse.builder()
                .id(s.getId())
                .nro(s.getNro())
                .fecha(s.getFecha())
                .fechaLimite(s.getFechaLimite())
                .estado(s.getEstado())
                .jefeLogistica(s.getJefeLogistica().nombreCompleto())
                .items(items)
                .proveedores(proveedorMapper.aResponseLista(List.copyOf(s.getProveedores())))
                .build();
    }

    private SolicitudItemResponse aItemResponse(ItemSolicitud i) {
        return SolicitudItemResponse.builder()
                .idProducto(i.getProducto().getId())
                .codigo(i.getProducto().getCodigo())
                .descripcion(i.getDescripcion())
                .cantidad(i.getCantidad())
                .build();
    }

    public ProductoResponse aProductoResponse(Producto p) {
        return ProductoResponse.builder()
                .id(p.getId())
                .codigo(p.getCodigo())
                .nombre(p.getNombre())
                .unidadMedida(p.getUnidadMedida())
                .tipo(p.getTipo())
                .build();
    }
}
