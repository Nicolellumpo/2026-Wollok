// Torneo de magos

// DOS MAGOS SE ENFRENTAN
    // EL MAGO QUE GANA OBTIENE PUNTOS DE ENERGIA MAGICA DEL OTRO MAGO QUE ALMACENA EN SU RESERVA PERSONAL (RESERVA PERSONAL TIENE PUNTOS DE ENERGIA MAGICA)
    // SI NO LO VENCE, NO PASA NADA

class Mago {
    const nombre
    const poderInnato
    const objetosMagicos = []
    var property energiaMagica
    var property resistenciaMagica
    var reserva
    var property nivel

    method poderTotal() = self.poderObjetoMagico() * self.poderInnato()

    method poderObjetoMagico() = objetosMagicos.sum { objeto => objeto.valorPoder(self) }

    method poderInnato() = poderInnato.max(1).min(10)

    method cantDeLetras() = nombre.size()

   /* method desafia(otroMago) {
        if (nivel.loVencePor(otroMago)){
           otroMago.transferirPuntos(self)
        } 
    }*/

    method desafiar(otroMago) {
        if (otroMago.loVencePor(self)) {
            reserva += otroMago.perderEnergia()
        }
    }

    method loVencePor(otroMago) = nivel.loVenceA(self, otroMago)
    
    method perderEnergia() {
        const puntosPerdidos = nivel.puntosQuePierde(self)
        energiaMagica -= puntosPerdidos
        return puntosPerdidos
    }
}



class Aprendiz {
   method loVenceA(mago, otroMago) = mago.resistenciaMagica() < otroMago.poderTotal()

   method puntosQuePierde(mago) = mago.energiaMagica() / 2
}

class Veterano {
    method loVenceA(mago, otroMago) =
        otroMago.poderTotal() >= 1.5 * mago.resistenciaMagica()

    method puntosQuePierde(mago) = mago.energiaMagica() / 4
}

class Inmortalizado {
    method loVenceA(mago, otroMago) = false
}

class ObjetoMagico {
    var property valorBase
    
    method valorPoder(mago) = valorBase + self.valorPorObjeto(mago)
    method valorPorObjeto(mago)
}

class Varita inherits ObjetoMagico {
    override method valorPorObjeto(mago) {
        if (mago.cantDeLetras().even())  
            valorBase * 0.50
        else  0
    }
}

class TunicaComun inherits ObjetoMagico {
    override method valorPorObjeto(mago) =
        2 * mago.resistenciaMagica()
}

class TunicaEpica inherits TunicaComun {
    override method valorPorObjeto(mago) = super(mago) + 10
}

class Amuleto {
   method valorPoder(mago) = 200
}

object ojota  {
    method valorPoder(mago) = 10 * mago.cantDeLetras()
}

// Parte B - Gremios de magos

class Gremio {
    const magos = []

    method cantDeMagos() = magos.size()

    method validarMagos() {
        if (self.cantDeMagos() < 2) {
            throw new DomainException(message = "No tiene al menos 2 magos")
        }
    }

    method poderTotal() =
        magos.sum { mago => mago.poderTotal() }

    method reservaDeEnergiaMagica() =
        magos.sum { mago => mago.reserva() }
    
    method resistenciaTotal() =
        magos.sum { mago => mago.resistenciaMagica() }

    method lider() =
        magos.max { mago => mago.poderTotal() }

    method loVencePor(atacante) =
        atacante.poderTotal() >
            self.resistenciaTotal() + self.lider().resistenciaMagica()

    method desafiar(otro) {
        if (otro.loVencePor(self)) 
            self.lider().agregarAReserva(otro.perderEnergia())
    }

    method perderEnergia() = magos.sum { mago => mago.perderEnergia() }

}

