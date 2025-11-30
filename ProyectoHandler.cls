public class ProyectoHandler {
    
    public static void assignResponsableOnCreation(List<Proyecto__c> newProyectos) {
        // User ID for Susana Mejia
        Id susanaMejiaId = '005ak00000GfahRAAR';
        
        for (Proyecto__c proyecto : newProyectos) {
            // Check if Estado_del_Proyecto__c is 'Planificado'
            if (proyecto.Estado_del_Proyecto__c == 'Planificado') {
                proyecto.Responsable_del_Proyecto__c = susanaMejiaId;
            }
        }
    }
}
