package org.dsa.shared.core.util;

//import org.springframework.transaction.annotation.Transactional;

import java.util.List;

public interface MvcService<ID, R, C, U> {
  R persist(C createPayload);
  //@Transactional(readOnly = true)
  R getById(ID id);
  // Collection<R> findAll();
  // Page<R> findAll(Pageable pageable);
  //@Transactional(readOnly = true)
  List<R> getAll();
  R modify(ID id, U updatePayload);
  Void remove(ID id);
}
