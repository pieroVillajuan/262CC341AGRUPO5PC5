package uni.isw.siclo.mapper;

import java.util.List;
import org.springframework.stereotype.Component;
import uni.isw.siclo.dto.ProveedorRequest;
import uni.isw.siclo.dto.ProveedorResponse;
import uni.isw.siclo.model.Proveedor;

@Component
public class ProveedorMapper {

    public Proveedor aEntidad(ProveedorRequest r) {
        Proveedor p = new Proveedor();
        p.setRuc(r.getRuc().trim());
        p.setRazonSocial(r.getRazonSocial().trim());
        p.setContacto(r.getContacto());
        p.setTelefono(r.getTelefono());
        p.setCorreo(r.getCorreo().trim());
        p.setDireccion(r.getDireccion());
        return p;
    }

    public ProveedorResponse aResponse(Proveedor p) {
        return ProveedorResponse.builder()
                .id(p.getId())
                .ruc(p.getRuc())
                .razonSocial(p.getRazonSocial())
                .contacto(p.getContacto())
                .telefono(p.getTelefono())
                .correo(p.getCorreo())
                .direccion(p.getDireccion())
                .estado(p.getEstado())
                .build();
    }

    public List<ProveedorResponse> aResponseLista(List<Proveedor> lista) {
        return lista.stream().map(p -> aResponse(p)).toList();
    }
}
