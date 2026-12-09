package co.sena.fem.dto;

import co.sena.fem.util.Celulares;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDate;

public record EmpleadoRequest(
    @NotBlank(message = "El documento es obligatorio")
    @Size(max = 15, message = "El documento no puede superar 15 caracteres") String documento,

    @NotBlank(message = "Los nombres son obligatorios") String nombres,
    @NotBlank(message = "Los apellidos son obligatorios") String apellidos,

    @NotBlank(message = "El celular es obligatorio")
    @Pattern(regexp = "\\d{10}", message = "El celular debe tener 10 dígitos") String celular,

    @Email(message = "El correo no tiene un formato válido") String correo,
    String direccion,

    @NotNull(message = "La fecha de nacimiento es obligatoria")
    @Past(message = "La fecha de nacimiento debe ser anterior a hoy") LocalDate fechaNacimiento,

    @NotNull(message = "Debe seleccionar un cargo") Integer cargoId,

    @NotNull(message = "El salario es obligatorio")
    @Positive(message = "El salario debe ser mayor que cero") BigDecimal salario
) {
    /** Acepta "300 123 4567", "+57 3001234567" o "573001234567" y lo deja en 10 dígitos antes de validar. */
    public EmpleadoRequest {
        celular = Celulares.normalizar(celular);
    }
}
