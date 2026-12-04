package co.sena.fem.service;

import co.sena.fem.dto.TipoPrestamoRequest;
import co.sena.fem.exception.RecursoNoEncontradoException;
import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.model.TipoPrestamo;
import co.sena.fem.repository.TipoPrestamoRepository;
import java.util.List;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;


@Service
public class TipoPrestamoService {
    private final TipoPrestamoRepository tipos;

    public TipoPrestamoService(TipoPrestamoRepository tipos) {
        this.tipos = tipos;
    }
    
    

    @Transactional(readOnly = true)
    public List<TipoPrestamo> listar() { return tipos.findAll(Sort.by("nombre")); }

    @Transactional
    public TipoPrestamo crear(TipoPrestamoRequest r) {
        if (tipos.existsByNombre(r.nombre().trim()))
            throw new ReglaNegocioException("Ya existe un tipo de préstamo con ese nombre");
        return tipos.save(aplicar(new TipoPrestamo(), r));
    }

    @Transactional
    public TipoPrestamo editar(Integer id, TipoPrestamoRequest r) {
        TipoPrestamo t = tipos.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("El tipo de préstamo no existe"));
        if (tipos.existsByNombreAndIdTipoNot(r.nombre().trim(), id))
            throw new ReglaNegocioException("Ya existe otro tipo de préstamo con ese nombre");
        return tipos.save(aplicar(t, r));
    }

    private TipoPrestamo aplicar(TipoPrestamo t, TipoPrestamoRequest r) {
        t.setNombre(r.nombre().trim());
        t.setMontoMax(r.montoMax());
        t.setPlazoMax(r.plazoMax());
        t.setTasa(r.tasa());
        return t;
    }
}