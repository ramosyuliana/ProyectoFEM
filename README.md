# FEM · Fondo de Empleados

## Descripción

Sistema para el fondo de empleados de una empresa que gestiona empleados y cargos, la afiliación y el
ahorro de los afiliados, los préstamos (vehículo, libre destinación, educativo y libranza) con su plan
de pagos, los descuentos por nómina y los reportes. Los documentos se firman digitalmente con un
**código de un solo uso (OTP) enviado por WhatsApp**:

- La actualización de datos de un empleado solo se aplica cuando el empleado la firma con su código.
- El préstamo solo queda **APROBADO** con dos firmas: primero el empleado y después la gerente. El
  documento firmado se exporta en PDF.

Arquitectura por capas: modelo, repositorio (acceso a datos), servicio (reglas de negocio) y
presentación (API REST + aplicación Flutter).

Taller FEM – Tecnólogo en Análisis y Desarrollo de Software (ADSO) – SENA, CIMM Regional Boyacá.

## Requisitos

| Componente | Versión |
|---|---|
| Java (JDK) | 21 o superior |
| Spring Boot (backend) | 3.3 – se compila con el `mvnw` incluido |
| MySQL | 8.0.16 o superior |
| Flutter (frontend) | 3.x |
| Docker Desktop | Para el envío real por WhatsApp (Evolution API) |

## Instalación

**1. Clonar el repositorio**
```bash
git clone https://github.com/ramosyuliana/ProyectoFEM.git
cd ProyectoFEM
```

**2. Crear la base de datos** ejecutando en MySQL los scripts de `Entregables/`, en este orden:
```
01_estructura.sql      tablas
02_datos_prueba.sql    datos de prueba
03_consultas.sql       consultas del taller
```

**3. Levantar el servicio de WhatsApp** (Evolution API, puerto 8080):
```bash
cd evolution-api
docker compose up -d
```
Sin WhatsApp se puede usar `fem.whatsapp.modo=simulado`: el código se muestra en pantalla y en el
log del servidor.

**4. Ejecutar el backend** (puerto 8081):
```bash
abrir el backend en netbeans y ejecutar el archivo FemApplication.java     # Windows: mvnw.cmd spring-boot:run
```

**5. Ejecutar la aplicación:**
```bash
cd fronted
flutter pub get
flutter run -d chrome
flutter run (si esta conectado un celular via USB con la depuración USB activa)
```
Para usar el backend un celular: En la carpeta con la misma ruta del frontend ejecutar en la terminal `adb reverse tcp:8081 tcp:8081`.

**6. Vincular WhatsApp:** en la app, como Responsable, entrar a *Conexión WhatsApp*, generar el
código QR y escanearlo desde WhatsApp › Dispositivos vinculados.

## Capturas de los módulos

### Pantalla principal

<img src="docs/capturas/01_pantalla_principal.jpg" alt="Pantalla principal" width="300">

### Módulo del responsable del fondo

<img src="docs/capturas/02_responsable_menu_1.jpg" alt="Menú del responsable del fondo (parte 1)" width="300"> <img src="docs/capturas/03_responsable_menu_2.jpg" alt="Menú del responsable del fondo (parte 2)" width="300">

### Módulo del gerente

<img src="docs/capturas/04_gerente_menu.jpg" alt="Menú del gerente" width="300">

### Módulo del empleado

<img src="docs/capturas/05_empleado_menu.jpg" alt="Menú del empleado" width="300">

## OTP

- **Flujo OTP:** envío del código por WhatsApp y firma.

### Vista del empleado (se solicita el código, llega a WhatsApp, se digita y se guarda la firma)

<img src="docs/capturas/06_otp_empleado_solicitud.jpg" alt="Se solicita el código" width="300">

<img src="docs/capturas/07_otp_empleado_whatsapp.jpg" alt="Llega el código por WhatsApp" width="500">

<img src="docs/capturas/08_otp_empleado_codigo.jpg" alt="Se digita el código" width="300"> <img src="docs/capturas/09_otp_empleado_firmado.jpg" alt="Se guarda la firma del empleado" width="300">

### Vista del gerente (solicita, llega el mensaje y se registra la firma)

<img src="docs/capturas/10_otp_gerente_solicitud.jpg" alt="Se solicita el código de la gerente" width="300">

<img src="docs/capturas/11_otp_gerente_whatsapp.jpg" alt="Llega el código por WhatsApp" width="500">

<img src="docs/capturas/12_otp_gerente_firmado.jpg" alt="Se registra la firma y el préstamo queda aprobado" width="300">
