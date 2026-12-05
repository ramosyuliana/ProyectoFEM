package co.sena.fem.service;

import co.sena.fem.dto.CargoRequest;
import co.sena.fem.exception.RecursoNoEncontradoException;
import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.model.Cargo;
import co.sena.fem.repository.CargoRepository;
import java.util.List;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class CargoService {
    private final CargoRepository cargos;

    public CargoService(CargoRepository cargos) {
        this.cargos = cargos;
    }
    
    

    @Transactional(readOnly = true)
    public List<Cargo> listar() { return cargos.findAll(Sort.by("nombre")); }

    @Transactional
    public Cargo crear(CargoRequest r) {
        if (cargos.existsByNombre(r.nombre().trim()))
            throw new ReglaNegocioException("Ya existe un cargo con ese nombre");
        Cargo c = new Cargo();
        c.setNombre(r.nombre().trim());
        c.setSalario(r.salario());
        return cargos.save(c);
    }

    @Transactional
    public Cargo editar(Integer id, CargoRequest r) {
        Cargo c = cargos.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("El cargo no existe"));

        c.setNombre(r.nombre().trim());
        c.setSalario(r.salario());
        return cargos.save(c);
    }
}
