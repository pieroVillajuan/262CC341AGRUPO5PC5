package uni.isw.siclo.repository;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import uni.isw.siclo.model.Producto;

public interface ProductoRepository extends JpaRepository<Producto, Long> {

    List<Producto> findAllByOrderByCodigo();
}
