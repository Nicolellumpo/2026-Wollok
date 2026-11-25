object  spa{
  method atender(persona)= persona.recibirMasajes() && persona.darseUnBanioDeVapor()
}
object olivia {
  var property gradoDeConcentracion =  4
  var property discutio = false

  
  method recibirMasajes(numeroDeMasaje)= if(numeroDeMasaje >= 3)5 else (gradoDeConcentracion + 2)
  method darseUnBanioDeVapor() = gradoDeConcentracion + 1
  method esFeliz()= gradoDeConcentracion > 7
  method discutir()= if (gradoDeConcentracion < 5) 0 else 5
  
}