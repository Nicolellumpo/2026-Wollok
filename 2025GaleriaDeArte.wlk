//-----------------------------------------------------------------------------------------------------------
//                                    2do Recu Objetos - Galeria de Arte 2025
//-----------------------------------------------------------------------------------------------------------

//-----------------------------------------------------------------------------------------------------------
//                                              Autor
//-----------------------------------------------------------------------------------------------------------

class Autor{
  const property nombre
  var property esFamoso

  method multiplicadorValor() = if (esFamoso) 10 else 1 
}

//-----------------------------------------------------------------------------------------------------------
//                                              Obra
//-----------------------------------------------------------------------------------------------------------
class Obra{
  const property autor
  const property anioCreacion
  var estado


  method valor()= self.valorTipo() * autor.multiplicadorValor() 
  method valorTipo()

  method precio()= estado.precioEstado(self.valor())

  method presupuestoEfectivo(presupuesto) = presupuesto

  method restaurar(presupuesto) {
    estado = estado.restaurado(self.presupuestoEfectivo(presupuesto))
  }

  method seExpone() = estado.permiteExponer(self)

}
//-----------------------------------------------------------------------------------------------------------
//                                        Tipos de Obras
//-----------------------------------------------------------------------------------------------------------
class Pintura inherits Obra{
    var property atractivo
    
    method indicePeriodo() =
        if (anioCreacion.between(1350, 1527)) 7
        else if (anioCreacion.between(476, 1349)) 3
        else 1
    override method valorTipo()= atractivo * self.indicePeriodo()

}

class Escultura inherits Obra{

    const valorMaterial
    const largo
    const ancho
    const alto

    override method valorTipo()= valorMaterial*self.volumen()
    method volumen()= largo*ancho*alto
}

class Intervencion inherits Obra{

  const  objetoIntervenido
  
  override method valorTipo()= objetoIntervenido.precio() + 10000

}

class ObjetoComun{
  const  property valor

  method precio()= valor
}
class Fresco inherits Pintura {
  override method valorTipo() = super() * 1.1
  override method presupuestoEfectivo(presupuesto) = super(presupuesto)* 0.8
}

//-----------------------------------------------------------------------------------------------------------
//                                            Estado
//-----------------------------------------------------------------------------------------------------------
class Deteriorada{
    
    const puntosDeterioro

    method precioEstado(presupuesto) = presupuesto - puntosDeterioro.div(10).min(presupuesto / 2)

    method restaurado(presupuesto) =
    if (presupuesto >= self.costoRestauracion()) sana else arruinada

    method costoRestauracion() = puntosDeterioro * 1000

    method permiteExponer(obra) = puntosDeterioro < 30 && obra.precio() < 100000

}

object arruinada{

    method precioEstado(presupuesto)= 0
    method restaurado(presupuesto) {
        throw new DomainException(message = "Una obra arruinada no puede restaurarse")
    }
    method permiteExponer(obra) = false
}
object sana{

    method precioEstado(presupuesto) = presupuesto
    method restaurado(presupuesto) = self
    method permiteExponer(obra) = true 
}

//-----------------------------------------------------------------------------------------------------------
//                                           Galeria
//-----------------------------------------------------------------------------------------------------------

object galeria{
  const obras = []

  method autoresEntre(inicio, fin) =
    obras.filter({ obra => obra.anioCreacion().between(inicio, fin) })
         .map({ obra => obra.autor().nombre() })
         .asSet()

  method valorTotalDe(autor) =
    obras.filter({ obra => obra.autor() == autor })
         .sum({ obra => obra.precio() })

  method obraMasCaraEnExposicion() =
   obras.filter({ obra => obra.seExpone() }).
   max({ obra => obra.precio() })

}