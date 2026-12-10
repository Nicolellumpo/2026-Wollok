class Empleado{
    var antiguedad
    var property cargo
    var property sucursal 
    const personalidad

    method sueldoMensual()= cargo.sueldoBase(self) + 100*antiguedad 
    
    method recategorizar(nuevoCargo){
        cargo = nuevoCargo
    }

    method cambiarSucursal(nuevaSucursal){
        sucursal = nuevaSucursal
    }
    
    method motivacion()= personalidad.motivacion(self).max(0).min(100)

    method cantidadColegas() = sucursal.cantidadColegas()

    method colegasQueCobranMas() = sucursal.cantidadEmpleadosQueCobranMas(self)
}
class Cargo{
    var cantHorasTrabajadasPorDia
    const diasLaborablesPorMes = 22

    
    method sueldoBase(empleado)= self.cantHorasTrabajadasPorDia() * 
                         self.diasLaborablesPorMes() * 
                         self.sueldoPorHora(empleado)
  
    method cantHorasTrabajadasPorDia() = cantHorasTrabajadasPorDia.max(4).min(8)

    method diasLaborablesPorMes() = diasLaborablesPorMes

    method sueldoPorHora(empleado)
}

class Recepcionista inherits Cargo {
    override method sueldoPorHora(empleado) = 15
}

class Pasante inherits Cargo{
 var diasPorEstudio

    override method sueldoPorHora(empleado) = 10
    override method diasLaborablesPorMes() = super() - diasPorEstudio
}

class Gerente inherits Cargo{
    //var cantColegas
    const plus

    override method sueldoPorHora(empleado) = 8 * (empleado.cantidadColegas()) + plus 
}

class VicepresidenteJunior inherits Gerente{

    override method sueldoPorHora(empleado) = super(empleado) * 1.03
}

class Sucursal {
    const property empleados= #{}
    var property presupuestoAsignado

    method esViablePresupuesto() = presupuestoAsignado >= self.sueldosTotales()

    method cantidadEmpleados()= empleados.size() 

    method cantidadColegas() = self.cantidadEmpleados() - 1

     method cantidadEmpleadosQueCobranMas(empleado){
       return empleados.count{colega => colega.sueldoMensual() > empleado.sueldoMensual()}
     }
    
    method sueldosTotales()= empleados.sum{empleado => empleado.sueldoMensual()}

    method transferirEmpleado(nuevaSucursal, empleado){
        self.validarPresupuestoEsViable(nuevaSucursal) 
        self.validarSucursalVieja()
        nuevaSucursal.agregarEmpleado(empleado)
        self.removerEmpleado(empleado)
        empleado.cambiarSucursal(nuevaSucursal)
    }

    method agregarEmpleado(nuevoEmpleado){
        empleados.add(nuevoEmpleado)
    }
    method removerEmpleado(empleado){
        empleados.remove(empleado)
    }
     
    method validarSucursalVieja() {
        if(self.cantidadColegas()< 3){
            throw new DomainException(message = "No tiene empleados suficientes para trasladarlo.")
        }
    }

    method validarPresupuestoEsViable(nuevaSucursal){
        if(!(nuevaSucursal.esViablePresupuesto())){
            throw new DomainException(message = "No tiene presupuesto suficiente la sucursal.")
        }
    }
}

class Personalidad{
    method motivacion(empleado)
}

class GenteCompetiva inherits Personalidad{
    override method motivacion(empleado)= 100 - 10*empleado.colegasQueCobranMas()
}

class GenteSociable inherits Personalidad{

    override method motivacion(empleado)= 15*(empleado.cantidadColegas() )
}

class Indiferente inherits Personalidad{
    const valor
    override method motivacion(empleado) = valor
}

class GenteCompleja inherits Personalidad{
    const personalidades = []
    override  method motivacion(empleado) = personalidades.sum({
        personalidad => personalidad.motivacion(empleado)}) / personalidades.size()
}