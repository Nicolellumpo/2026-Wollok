// -------------------------------------------------------------------------------------------------------------------
//                                      AYUDANTES Y MAZMORRAS
// -------------------------------------------------------------------------------------------------------------------

// ---------- Ayudantes ----------
class Ayudante {
  const property aniosAyudantia
  const conceptosQueLeGustan = #{}

  method paciencia() = 45 - aniosAyudantia

  method leGusta(concepto) = conceptosQueLeGustan.contains(concepto)

  method puedeExplicar(concepto, estudiante) =
    estudiante.aceptaAyudaDe(self, concepto)
}

// ---------- Estudiantes ----------
class Estudiante {
  const property nombre
  const property conceptos = #{}

  method aceptaAyudaDe(ayudante, concepto)

  method dificultad() = conceptos.size()
}

class Disociativo inherits Estudiante {
  const pacienciaRequerida

  override method aceptaAyudaDe(ayudante, concepto) =
    ayudante.paciencia() >= pacienciaRequerida

  override method dificultad() = super() + 1
}

class Exigente inherits Estudiante {
  override method aceptaAyudaDe(ayudante, concepto) =
    ayudante.leGusta(concepto)
}

class Amigable inherits Estudiante {
  const amigos = #{}

  override method aceptaAyudaDe(ayudante, concepto) =
    amigos.contains(ayudante)
}

// ---------- Tareas ----------
class Tarea {
  const property dificultad
  const property cremosidad

  method picante() = 10 * dificultad - cremosidad
}

// ---------- Cursos ----------
class Curso {
  const cronograma = #{}
  const property ayudantes = #{}
  const property caldero
  var property experiencia = 0

  method aumentarExperiencia(puntos) {
    experiencia += puntos
  }

  // PUNTO 2
  method puedeEntregar(estudiante) =
    self.cubreCronograma(estudiante) && self.puedeExplicarTodos(estudiante)

  method cubreCronograma(estudiante) =
    estudiante.conceptos().all({ concepto => cronograma.contains(concepto) })

  method puedeExplicarTodos(estudiante) =
    estudiante.conceptos().all({ concepto =>
      ayudantes.any({ ayudante => ayudante.puedeExplicar(concepto, estudiante) })
    })

  method cremosidadPara(estudiante) =
    ayudantes.count({ ayudante =>
      estudiante.conceptos().any({ concepto => ayudante.puedeExplicar(concepto, estudiante) })
    })

  // PUNTO 3
  method recibirEntrega(estudiante) {
    if (!self.puedeEntregar(estudiante)) {
      throw new DomainException(message = estudiante.nombre() + " no puede entregar la tarea en este curso")
    }
    const tarea = new Tarea(
      dificultad = estudiante.dificultad(),
      cremosidad = self.cremosidadPara(estudiante)
    )
    caldero.agregarTarea(tarea)
  }
}

// ---------- Estados del Caldero ----------
object apagado {
  method acepta(tarea) = true

  method saborTareas(tareas) = tareas.sum({ tarea => tarea.picante() }) / 2

  method preparar(caldero) {
    caldero.estado(new Prendido(fuego = 2 * caldero.cantidadAyudantes()))
  }
}

class Prendido {
  var fuego

  method acepta(tarea) = tarea.picante() > fuego

  method saborTareas(tareas) = apagado.saborTareas(tareas) + 2 * fuego

  method preparar(caldero) {
    fuego += 5
  }
}

object sucio {
  method acepta(tarea) = false

  method saborTareas(tareas) = 0

  method preparar(caldero) {
    throw new DomainException(message = "No se puede hacer un festín con un caldero sucio")
  }
}

// ---------- Calderos (Punto 4 y Punto 5) ----------
class Caldero {
  const capacidadMaxima
  const tareas = []
  var property estado = apagado
  const cursos = #{}
  method registrarCurso(curso) {
    cursos.add(curso)
  }

  method ayudantes() = cursos.flatMap({ curso => curso.ayudantes() }).asSet()

  method cantidadAyudantes() = self.ayudantes().size()

  method estaLleno() = tareas.size() >= capacidadMaxima

  method agregarTarea(tarea) {
    if (self.estaLleno()) {
      throw new DomainException(message = "El caldero está lleno")
    }
    if (!estado.acepta(tarea)) {
      throw new DomainException(message = "El estado actual del caldero no acepta la tarea")
    }
    tareas.add(tarea)
  }

  // PUNTO 4.a: Sabor del caldero
  method sabor() = self.cantidadAyudantes() * estado.saborTareas(tareas)

  // PUNTO 4.b: Festín de fin de año
  method hacerFestin() {
    estado.preparar(self)
    const saborFinal = self.sabor()
    cursos.forEach({ curso => curso.aumentarExperiencia(saborFinal) })
    tareas.clear()
    estado = sucio
  }
}

// PUNTO 5
class CalderoCompartido inherits Caldero {
  override method sabor() = super() + 10
}