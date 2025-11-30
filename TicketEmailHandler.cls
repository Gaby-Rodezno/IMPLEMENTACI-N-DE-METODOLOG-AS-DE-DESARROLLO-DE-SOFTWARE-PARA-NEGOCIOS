public class TicketEmailHandler {
    
    /**
     * Sends email notifications when Estado__c or Prioridad__c fields change
     * @param newTickets - List of new ticket records
     * @param oldTicketsMap - Map of old ticket records
     */
    public static void sendEmailOnFieldChange(List<Tickets__c> newTickets, Map<Id, Tickets__c> oldTicketsMap) {
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        
        // Query for User email addresses for Solicitante__c
        Set<Id> solicitanteIds = new Set<Id>();
        for (Tickets__c ticket : newTickets) {
            if (ticket.Solicitante__c != null) {
                solicitanteIds.add(ticket.Solicitante__c);
            }
        }
        
        // Get user emails
        Map<Id, User> solicitanteMap = new Map<Id, User>(
            [SELECT Id, Email, Name FROM User WHERE Id IN :solicitanteIds]
        );
        
        // Process each ticket for changes
        for (Tickets__c newTicket : newTickets) {
            Tickets__c oldTicket = oldTicketsMap.get(newTicket.Id);
            
            // Check if Estado__c or Prioridad__c changed
            Boolean estadoChanged = newTicket.Estado__c != oldTicket.Estado__c;
            Boolean prioridadChanged = newTicket.Prioridad__c != oldTicket.Prioridad__c;
            
            if ((estadoChanged || prioridadChanged) && newTicket.Solicitante__c != null) {
                User solicitante = solicitanteMap.get(newTicket.Solicitante__c);
                
                if (solicitante != null && solicitante.Email != null) {
                    Messaging.SingleEmailMessage email = createEmailNotification(
                        newTicket, 
                        oldTicket, 
                        solicitante, 
                        estadoChanged, 
                        prioridadChanged
                    );
                    emailsToSend.add(email);
                }
            }
        }
        
        // Send all emails
        if (!emailsToSend.isEmpty()) {
            try {
                Messaging.sendEmail(emailsToSend);
            } catch (Exception e) {
                System.debug('Error sending emails: ' + e.getMessage());
            }
        }
    }
    
    /**
     * Creates an email message for ticket changes
     */
    private static Messaging.SingleEmailMessage createEmailNotification(
        Tickets__c newTicket, 
        Tickets__c oldTicket, 
        User solicitante,
        Boolean estadoChanged,
        Boolean prioridadChanged
    ) {
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        
        // Set recipient
        email.setToAddresses(new String[] { solicitante.Email });
        
        // Set subject
        String subject = 'Actualización de Ticket: ' + (newTicket.Numero_de_Ticket__c != null ? newTicket.Numero_de_Ticket__c : newTicket.Name);
        email.setSubject(subject);
        
        // Build email body
        String body = buildEmailBody(newTicket, oldTicket, solicitante, estadoChanged, prioridadChanged);
        email.setHtmlBody(body);
        
        return email;
    }
    
    /**
     * Builds the HTML email body
     */
    private static String buildEmailBody(
        Tickets__c newTicket, 
        Tickets__c oldTicket, 
        User solicitante,
        Boolean estadoChanged,
        Boolean prioridadChanged
    ) {
        String body = '<html><body>';
        body += '<h2>Hola ' + solicitante.Name + ',</h2>';
        body += '<p>Su ticket ha sido actualizado con los siguientes cambios:</p>';
        body += '<table border="1" cellpadding="5" cellspacing="0" style="border-collapse: collapse;">';
        body += '<tr><th>Campo</th><th>Valor Anterior</th><th>Valor Nuevo</th></tr>';
        
        if (estadoChanged) {
            body += '<tr>';
            body += '<td><strong>Estado</strong></td>';
            body += '<td>' + (oldTicket.Estado__c != null ? oldTicket.Estado__c : 'N/A') + '</td>';
            body += '<td>' + (newTicket.Estado__c != null ? newTicket.Estado__c : 'N/A') + '</td>';
            body += '</tr>';
        }
        
        if (prioridadChanged) {
            body += '<tr>';
            body += '<td><strong>Prioridad</strong></td>';
            body += '<td>' + (oldTicket.Prioridad__c != null ? oldTicket.Prioridad__c : 'N/A') + '</td>';
            body += '<td>' + (newTicket.Prioridad__c != null ? newTicket.Prioridad__c : 'N/A') + '</td>';
            body += '</tr>';
        }
        
        body += '</table>';
        body += '<br/>';
        body += '<p><strong>Detalles del Ticket:</strong></p>';
        body += '<ul>';
        body += '<li><strong>Número de Ticket:</strong> ' + (newTicket.Numero_de_Ticket__c != null ? newTicket.Numero_de_Ticket__c : newTicket.Name) + '</li>';
        body += '<li><strong>Asunto:</strong> ' + (newTicket.Asunto__c != null ? newTicket.Asunto__c : 'N/A') + '</li>';
        body += '<li><strong>Estado Actual:</strong> ' + (newTicket.Estado__c != null ? newTicket.Estado__c : 'N/A') + '</li>';
        body += '<li><strong>Prioridad Actual:</strong> ' + (newTicket.Prioridad__c != null ? newTicket.Prioridad__c : 'N/A') + '</li>';
        body += '</ul>';
        body += '<p>Gracias por utilizar nuestro sistema de tickets.</p>';
        body += '</body></html>';
        
        return body;
    }
}
