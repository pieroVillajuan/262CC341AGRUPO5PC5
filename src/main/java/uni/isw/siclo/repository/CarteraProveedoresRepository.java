package uni.isw.siclo.repository;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import uni.isw.siclo.model.CarteraProveedores;

public interface CarteraProveedoresRepository extends JpaRepository<CarteraProveedores, Long> {

    Optional<CarteraProveedores> findFirstByOrderById();
}
