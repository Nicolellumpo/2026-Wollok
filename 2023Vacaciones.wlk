// -------------------------------------------------------------------------------------------------------------------
//                                      MODELO 2023 - Vacaciones
// -------------------------------------------------------------------------------------------------------------------
// ---------- PUNTO 1: Lugares ----------
class Lugar {
  const property nombre

  method cantidadLetras() = nombre.size()
  method esDivertido() = self.cantidadLetras().even() && self.cumpleCondicionDivertido()
  method esRaro() = self.cantidadLetras() > 10

  method cumpleCondicionDivertido()   // lo define cada tipo de lugar
  method esTranquilo()                // lo define cada tipo de lugar
}

class Ciudad inherits Lugar {
  const habitantes
  const property atracciones = []
  const decibeles

  override method cumpleCondicionDivertido() = atracciones.size() > 3 && habitantes > 100000
  override method esTranquilo() = decibeles < 20
}

class Pueblo inherits Lugar {
  const property extension
  const anioFundacion
  const provincia

  method esDelLitoral() = ["Entre Ríos", "Corrientes", "Misiones"].contains(provincia)

  override method cumpleCondicionDivertido() = anioFundacion < 1800 || self.esDelLitoral()
  override method esTranquilo() = provincia == "La Pampa"
}

class Balneario inherits Lugar {
  const metrosPlaya
  const marPeligroso
  const tienePeatonal

  override method cumpleCondicionDivertido() = metrosPlaya > 300 && marPeligroso
  override method esTranquilo() = !tienePeatonal
}

// ---------- PUNTO 2: Personas ----------
object tranquilidad {
  method acepta(lugar) = lugar.esTranquilo()
}

object diversion {
  method acepta(lugar) = lugar.esDivertido()
}

object rareza {
  method acepta(lugar) = lugar.esRaro()
}

class Combinada {
  const preferencias = []

  method agregarPreferencia(preferencia) { preferencias.add(preferencia) }
  method acepta(lugar) = preferencias.any({ pref => pref.acepta(lugar) })
}

class Persona {
  var property preferencia
  const presupuestoMaximo

  method iriaA(lugar) = preferencia.acepta(lugar)
  method aceptaMonto(monto) = monto <= presupuestoMaximo
  method aceptaLugares(lugares) = lugares.all({ lugar => self.iriaA(lugar) })
}

// ---------- PUNTO 3: Tour ----------
class Tour {
  const fechaSalida
  const cantidadRequerida
  const lugares
  const montoPorPersona
  const personas = []

  method estaConfirmado() = personas.size() == cantidadRequerida
  method estaPendiente() = personas.size() < cantidadRequerida

  method agregarPersona(persona) {
    self.validarAgregar(persona)
    personas.add(persona)
  }

  method validarAgregar(persona) {
    if (self.estaConfirmado())
      throw new DomainException(message = "El tour ya está confirmado")
    if (!persona.aceptaMonto(montoPorPersona))
      throw new DomainException(message = "El monto supera el presupuesto de la persona")
    if (!persona.aceptaLugares(lugares))
      throw new DomainException(message = "Hay lugares que no le sirven a la persona")
  }

  method bajarPersona(persona) { personas.remove(persona) }

  // ---------- PUNTO 4 (soporte) ----------
  method saleesteAnio() = fechaSalida.year() == new Date().year()
  method montoTotal() = montoPorPersona * personas.size()
}

// ---------- PUNTO 4: Reportes ----------
object agencia {
  const tours = []

  method toursPendientes() = tours.filter({ tour => tour.estaPendiente() })

  method totalToursDeEsteAnio() =
    tours.filter({ tour => tour.saleEsteAnio() }).sum({ tour => tour.montoTotal() })
}