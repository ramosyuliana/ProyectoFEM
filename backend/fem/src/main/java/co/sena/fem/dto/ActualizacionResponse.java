package co.sena.fem.dto;

import java.time.LocalDateTime;
import java.util.Map;


public record ActualizacionResponse(Integer idActualizacion, Integer idEmpleado, String estado,
                                    Map<String, String> datosNuevos, LocalDateTime fechaSolicitud,
                                    LocalDateTime fechaAplicacion, String mensaje,String codigoSimulado) { }