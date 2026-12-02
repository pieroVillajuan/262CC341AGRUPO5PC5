package uni.isw.siclo.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDate;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "cartera_proveedores")
@Getter
@Setter
@NoArgsConstructor
public class CarteraProveedores {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_cartera_proveedores")
    private Long id;

    @Column(name = "fecha_actualizacion", nullable = false)
    private LocalDate fechaActualizacion;
}
