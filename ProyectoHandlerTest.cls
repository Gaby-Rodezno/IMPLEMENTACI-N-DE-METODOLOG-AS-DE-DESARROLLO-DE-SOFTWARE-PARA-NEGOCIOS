@isTest
public class ProyectoHandlerTest {
    
    @isTest
    static void testAssignResponsableWhenEstadoPlanificado() {
        // Create a Proyecto with Estado_del_Proyecto__c as 'Planificado'
        Proyecto__c proyecto = new Proyecto__c(
            Name = 'Test Proyecto',
            Estado_del_Proyecto__c = 'Planificado'
        );
        
        Test.startTest();
        insert proyecto;
        Test.stopTest();
        
        // Query the inserted record
        Proyecto__c insertedProyecto = [SELECT Id, Responsable_del_Proyecto__c, Estado_del_Proyecto__c 
                                         FROM Proyecto__c 
                                         WHERE Id = :proyecto.Id];
        
        // Assert that Responsable_del_Proyecto__c is set to Susana Mejia's ID
        System.assertEquals('005ak00000GfahRAAR', insertedProyecto.Responsable_del_Proyecto__c, 
                           'Responsable should be assigned to Susana Mejia');
    }
    
    @isTest
    static void testNoAssignResponsableWhenEstadoNotPlanificado() {
        // Create a Proyecto with Estado_del_Proyecto__c as something other than 'Planificado'
        Proyecto__c proyecto = new Proyecto__c(
            Name = 'Test Proyecto 2',
            Estado_del_Proyecto__c = 'En Progreso'
        );
        
        Test.startTest();
        insert proyecto;
        Test.stopTest();
        
        // Query the inserted record
        Proyecto__c insertedProyecto = [SELECT Id, Responsable_del_Proyecto__c, Estado_del_Proyecto__c 
                                         FROM Proyecto__c 
                                         WHERE Id = :proyecto.Id];
        
        // Assert that Responsable_del_Proyecto__c is NOT set
        System.assertEquals(null, insertedProyecto.Responsable_del_Proyecto__c, 
                           'Responsable should not be assigned when Estado is not Planificado');
    }
}
