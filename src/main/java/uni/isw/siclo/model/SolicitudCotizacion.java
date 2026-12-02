package uni.isw.siclo.model;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.JoinTable;
import jakarta.persistence.ManyToMany;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "solicitud_cotizacion")
@Getter
@Setter
@NoArgsConstructor
public class SolicitudCotizacion {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_solicitud_cotizacion")
    private Long id;

    @Column(name = "nro", nullable = false, length = 20, unique = true)
    private String nro;

    @Column(name = "fecha", nullable = false)
    private LocalDate fecha;

    @Column(name = "fecha_limite", nullable = false)
    private LocalDate fechaLimite;

    @Column(name = "estado", nullable = false, length = 20)
    private String estado = "EMITIDA";

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_jefe_logistica", nullable = false)
    private Empleado jefeLogistica;

    // los items se guardan junto con la solicitud (cascade)
    @OneToMany(mappedBy = "solicitud", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<ItemSolicitud> items = new ArrayList<>();

    // tabla intermedia solicitud_proveedor
    @ManyToMany
    @JoinTable(name = "solicitud_proveedor",
            joinColumns = @JoinColumn(name = "id_solicitud_cotizacion"),
            inverseJoinColumns = @JoinColumn(name = "id_proveedor"))
    private Set<Proveedor> proveedores = new LinkedHashSet<>();

        public void agregarItem(ItemSolicitud item) {
        item.setSolicitud(this);
        items.add(item);
    }
}
