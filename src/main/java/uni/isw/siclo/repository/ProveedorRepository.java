package uni.isw.siclo.repository;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import uni.isw.siclo.model.Proveedor;

public interface ProveedorRepository extends JpaRepository<Proveedor, Long> {

    // Spring arma la consulta con el nombre del metodo
    boolean existsByRuc(String ruc);

    @Query("select p from Proveedor p "
         + "where p.ruc like concat('%', :texto, '%') "
         + "or lower(p.razonSocial) like lower(concat('%', :texto, '%')) "
         + "order by p.razonSocial")
    List<Proveedor> buscar(@Param("texto") String texto);
}
