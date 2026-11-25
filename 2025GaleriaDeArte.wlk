// -------------------------------------------------------------------------------------------------------------------
//                                      Galeria De Arte
// -------------------------------------------------------------------------------------------------------------------
// ---------- Autor ----------
class Autor {
  const property nombre
  var property esFamoso

  method multiplicadorValor() = if (esFamoso) 10 else 1
}

// ---------- Estados de deterioro (patrón State) ----------
object sana {
  method valorFinal(valorOriginal) = valorOriginal
  method restaurado(presupuesto) = self
  method permiteExponer(obra) = true
}

class Deteriorada {
  const puntos

  method costoRestauracion() = puntos * 1000

  method valorFinal(valorOriginal) =
    valorOriginal - puntos.div(10).min(valorOriginal / 2)

  method restaurado(presupuesto) =
    if (presupuesto >= self.costoRestauracion()) sana else arruinada

  method permiteExponer(obra) = puntos < 30 && obra.valor() < 100000
}

object arruinada {
  method valorFinal(valorOriginal) = 0

  method restaurado(presupuesto) {
    throw new DomainException(message = "Una obra arruinada no puede restaurarse")
  }

  method permiteExponer(obra) = false
}

// ---------- Obras ----------
class Obra {
  const property autor
  const property anioCreacion
  var property estado

  method valorSegunTipo()                       // lo define cada tipo de obra

  method valorOriginal() = self.valorSegunTipo() * autor.multiplicadorValor()
  method valor() = estado.valorFinal(self.valorOriginal())

  method presupuestoEfectivo(presupuesto) = presupuesto

  // PUNTO 2
  method restaurar(presupuesto) {
    estado = estado.restaurado(self.presupuestoEfectivo(presupuesto))
  }

  method seExpone() = estado.permiteExponer(self)
}

class Pintura inherits Obra {
  const atractivo

  method indicePeriodo() =
    if (anioCreacion.between(1350, 1527)) 7
    else if (anioCreacion.between(476, 1349)) 3
    else 1

  override method valorSegunTipo() = atractivo * self.indicePeriodo()
}

class Escultura inherits Obra {
  const valorMaterial
  const largo
  const ancho
  const alto

  override method valorSegunTipo() = valorMaterial * largo * ancho * alto
}

class ObjetoComun {
  const property valor
}

class Intervencion inherits Obra {
  const objetoIntervenido   // un ObjetoComun u otra Obra: ambos entienden valor()

  override method valorSegunTipo() = objetoIntervenido.valor() + 10000
}

// ---------- PUNTO 4 ----------
class Fresco inherits Pintura {
  override method valorSegunTipo() = super() * 1.1
  override method presupuestoEfectivo(presupuesto) = presupuesto * 0.8
}

// ---------- PUNTO 3: Galería ----------
object galeria {
  const obras = []

  method autoresEntre(inicio, fin) =
    obras.filter({ obra => obra.anioCreacion().between(inicio, fin) })
         .map({ obra => obra.autor().nombre() })
         .asSet()

  method valorTotalDe(autor) =
    obras.filter({ obra => obra.autor() == autor })
         .sum({ obra => obra.valor() })

  method obrasEnExposicion() = obras.filter({ obra => obra.seExpone() })

  method obraMasCaraEnExposicion() =
    self.obrasEnExposicion().max({ obra => obra.valor() })
}