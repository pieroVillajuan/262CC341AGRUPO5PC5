package uni.isw.siclo.repository;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import uni.isw.siclo.model.SolicitudCotizacion;

public interface SolicitudCotizacionRepository extends JpaRepository<SolicitudCotizacion, Long> {

    List<SolicitudCotizacion> findAllByOrderByIdDesc();
}
