package uni.isw.siclo.repository;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import uni.isw.siclo.model.Empleado;

public interface EmpleadoRepository extends JpaRepository<Empleado, Long> {

    Optional<Empleado> findByIdAndCargo(Long id, String cargo);

    Optional<Empleado> findFirstByCargoOrderById(String cargo);
}
