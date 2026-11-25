
// -------------------------------------------------------------------------------------------------------------------
//                                      MODELO 2019 - El Asadito
// -------------------------------------------------------------------------------------------------------------------
/// ---------- Comida ----------
class Comida {
  const property nombre
  const property calorias
  const property esCarne

  method esPesada() = calorias > 500
}

object oms {
  var property caloriasRecomendadas = 500
}

// ---------- PUNTO 1: criterios para pasar elementos ----------
object sordo {
  method pasar(dador, receptor, elemento) {
    dador.entregarElemento(dador.elementosCerca().first(), receptor)
  }
}

object todosLosElementos {
  method pasar(dador, receptor, elemento) {
    dador.elementosCerca().copy().forEach({ e => dador.entregarElemento(e, receptor) })
  }
}

object cambiarPosicion {
  method pasar(dador, receptor, elemento) {
    dador.intercambiarPosicionCon(receptor)
  }
}

object pasarElemento {
  method pasar(dador, receptor, elemento) {
    dador.entregarElemento(elemento, receptor)
  }
}

// ---------- PUNTO 2: criterios para elegir comida ----------
object vegetariano {
  method acepta(comida) = !comida.esCarne()
}

object dietetico {
  method acepta(comida) = comida.calorias() < oms.caloriasRecomendadas()
}

class Alternado {
  var aceptaLaProxima = true

  method acepta(comida) {
    const resultado = aceptaLaProxima
    aceptaLaProxima = !aceptaLaProxima
    return resultado
  }
}

class Combinacion {
  const criterios = []

  method acepta(comida) = criterios.all({ criterio => criterio.acepta(comida) })
}

// ---------- Comensal ----------
class Comensal {
  var property posicion
  const property elementosCerca = []
  const comidas = []
  var property criterioPasar
  var property criterioComida

  // PUNTO 1
  method pedirElemento(otro, elemento) {
    otro.pasarElemento(self, elemento)
  }

  method pasarElemento(receptor, elemento) {
    if (!elementosCerca.contains(elemento))
      throw new DomainException(message = "No tengo ese elemento")
    criterioPasar.pasar(self, receptor, elemento)
  }

  method entregarElemento(elemento, receptor) {
    elementosCerca.remove(elemento)
    receptor.recibirElemento(elemento)
  }

  method recibirElemento(elemento) { elementosCerca.add(elemento) }

  method intercambiarPosicionCon(otro) {
    const miPosicion = posicion
    posicion = otro.posicion()
    otro.posicion(miPosicion)
  }

  // PUNTO 2
  method recibirComida(comida) {
    if (criterioComida.acepta(comida)) comidas.add(comida)
  }

  // PUNTO 3
  method estaPipon() = comidas.any({ comida => comida.esPesada() })

  // PUNTO 4
  method estaPasandoBien() = !comidas.isEmpty() && self.condicionPropia()
  method condicionPropia()
  method comioCarne() = comidas.any({ comida => comida.esCarne() })
}

class Osky inherits Comensal {
  override method condicionPropia() = true
}

class Moni inherits Comensal {
  override method condicionPropia() = posicion == 11
}

class Facu inherits Comensal {
  override method condicionPropia() = self.comioCarne()
}

class Vero inherits Comensal {
  override method condicionPropia() = elementosCerca.size() <= 3
}