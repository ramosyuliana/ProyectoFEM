package co.sena.fem.repository;

import co.sena.fem.model.Firma;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface FirmaRepository extends JpaRepository<Firma, Integer> {
    Optional<Firma> findFirstByDocTipoAndReferenciaIdAndFirmanteOrderByIdFirmaDesc(
            String docTipo, Integer referenciaId, String firmante);

    List<Firma> findByDocTipoAndReferenciaIdAndFirmanteAndEstado(
            String docTipo, Integer referenciaId, String firmante, String estado);

    Optional<Firma> findFirstByDocTipoAndReferenciaIdAndFirmanteAndEstadoOrderByIdFirmaDesc(
            String docTipo, Integer referenciaId, String firmante, String estado);

    boolean existsByDocTipoAndReferenciaIdAndFirmanteAndEstado(
            String docTipo, Integer referenciaId, String firmante, String estado);
}