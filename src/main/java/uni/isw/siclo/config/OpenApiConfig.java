package uni.isw.siclo.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Contact;
import io.swagger.v3.oas.models.info.Info;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI sicloOpenAPI() {
        return new OpenAPI().info(new Info()
                .title("SICLO - API REST")
                .version("1.0")
                .description("Sistema Integrado de Control Logístico de Urbano Express Perú S.A. "
                        + "Casos de uso implementados: 1.0 Solicitar Cotización, 1.1 Buscar Proveedor y 8.0 Registrar Proveedor.")
                .contact(new Contact().name("Ingeniería de Software - Grupo 5 (UNI)")));
    }
}
