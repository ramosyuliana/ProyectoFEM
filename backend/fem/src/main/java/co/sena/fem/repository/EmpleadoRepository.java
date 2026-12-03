/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package co.sena.fem.repository;

import co.sena.fem.model.Empleado;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
/**
 *
 * @author Admin
 */
public interface EmpleadoRepository extends JpaRepository<Empleado,Integer>{
    boolean existsByDocumento(String documento);
    boolean existsByCelular(String celular);
   
 
    @Query("select e from Empleado e where e.documento = :q or lower(e.apellidos) like lower(concat('%', :q, '%')) order by e.apellidos, e.nombres")
            
    List<Empleado> buscar(@Param("q") String q);

    List<Empleado> findByActivoTrueOrderByApellidosAscNombresAsc();
}
