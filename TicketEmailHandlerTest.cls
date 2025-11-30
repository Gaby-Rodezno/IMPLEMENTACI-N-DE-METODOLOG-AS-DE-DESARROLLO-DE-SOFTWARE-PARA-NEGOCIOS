@isTest
public class TicketEmailHandlerTest {
    
    @TestSetup
    static void setupTestData() {
        // Create test user
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'Solicitante',
            Email = 'testsolicitante@example.com',
            Username = 'testsolicitante' + System.currentTimeMillis() + '@example.com',
            Alias = 'tsolici',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;
        
        // Create test ticket
        Tickets__c testTicket = new Tickets__c(
            Asunto__c = 'Test Ticket',
            Descripcion__c = 'Test Description',
            Estado__c = 'Abierto',
            Prioridad__c = 'Media',
            Solicitante__c = testUser.Id
        );
        insert testTicket;
    }
    
    @isTest
    static void testEstadoChange() {
        // Get test ticket
        Tickets__c ticket = [SELECT Id, Estado__c, Prioridad__c FROM Tickets__c LIMIT 1];
        
        // Track emails sent
        Integer emailsBefore = Limits.getEmailInvocations();
        
        Test.startTest();
        // Update Estado
        ticket.Estado__c = 'En Progreso';
        update ticket;
        Test.stopTest();
        
        // Verify email was sent (in test context, emails are not actually sent but limits are tracked)
        Integer emailsAfter = Limits.getEmailInvocations();
        System.assert(emailsAfter > emailsBefore, 'Email should have been sent for Estado change');
    }
    
    @isTest
    static void testPrioridadChange() {
        // Get test ticket
        Tickets__c ticket = [SELECT Id, Estado__c, Prioridad__c FROM Tickets__c LIMIT 1];
        
        Test.startTest();
        // Update Prioridad
        ticket.Prioridad__c = 'Alta';
        update ticket;
        Test.stopTest();
        
        // Verify email was sent
        Integer emailsSent = Limits.getEmailInvocations();
        System.assert(emailsSent > 0, 'Email should have been sent for Prioridad change');
    }
    
    @isTest
    static void testBothFieldsChange() {
        // Get test ticket
        Tickets__c ticket = [SELECT Id, Estado__c, Prioridad__c FROM Tickets__c LIMIT 1];
        
        Test.startTest();
        // Update both fields
        ticket.Estado__c = 'Cerrado';
        ticket.Prioridad__c = 'Baja';
        update ticket;
        Test.stopTest();
        
        // Verify email was sent
        Integer emailsSent = Limits.getEmailInvocations();
        System.assert(emailsSent > 0, 'Email should have been sent for multiple field changes');
    }
    
    @isTest
    static void testNoFieldChange() {
        // Get test ticket
        Tickets__c ticket = [SELECT Id, Estado__c, Prioridad__c, Asunto__c FROM Tickets__c LIMIT 1];
        
        Integer emailsBefore = Limits.getEmailInvocations();
        
        Test.startTest();
        // Update different field (not Estado or Prioridad)
        ticket.Asunto__c = 'Updated Subject';
        update ticket;
        Test.stopTest();
        
        // Verify no email was sent
        Integer emailsAfter = Limits.getEmailInvocations();
        System.assertEquals(emailsBefore, emailsAfter, 'No email should be sent when Estado and Prioridad are unchanged');
    }
    
    @isTest
    static void testNoSolicitante() {
        // Create ticket without Solicitante
        Tickets__c ticket = new Tickets__c(
            Asunto__c = 'Test No Solicitante',
            Descripcion__c = 'Test Description',
            Estado__c = 'Abierto',
            Prioridad__c = 'Media'
        );
        insert ticket;
        
        Integer emailsBefore = Limits.getEmailInvocations();
        
        Test.startTest();
        // Update Estado
        ticket.Estado__c = 'En Progreso';
        update ticket;
        Test.stopTest();
        
        // Verify no email was sent (no Solicitante)
        Integer emailsAfter = Limits.getEmailInvocations();
        System.assertEquals(emailsBefore, emailsAfter, 'No email should be sent when there is no Solicitante');
    }
}
