public with sharing class SpeakerController 
{
    @AuraEnabled(cacheable=true)
    public static List<Speaker__c> searchSpeakers(String name, String speciality) 
    {

        String nameFilter = '%' + (name == null ? '' : name) + '%';

        String query = 'SELECT Id, Name, Email__c, Speciality__c, Bio__c FROM Speaker__c WHERE Name LIKE :nameFilter';

        if (String.isNotBlank(speciality) && speciality != 'None') {
            query += ' AND Speciality__c = :speciality';
        }

        return Database.query(query);
   }

    @AuraEnabled(cacheable=true)
    public static List<Date> getBookedDates(Id speakerId) {

        if (speakerId == null) return new List<Date>();

        List<Speaker_Assignment__c> records = [
            SELECT Session__r.Session_Date__c
            FROM Speaker_Assignment__c
            WHERE Speaker__c = :speakerId
            AND Session__r.Session_Date__c >= :Date.today()
        ];

        List<Date> result = new List<Date>();
        for (Speaker_Assignment__c sa : records) {
            result.add(sa.Session__r.Session_Date__c);
        }
        return result;
    }

    @AuraEnabled(cacheable=true)
    public static Boolean checkAvailability(Id speakerId, Date sessionDate) {

        if (speakerId == null || sessionDate == null) {
            throw new AuraHandledException('Speaker and Date are required.');
        }

        if (sessionDate < Date.today()) {
            throw new AuraHandledException('Past dates are not allowed.');
        }

        List<Speaker_Assignment__c> existing = [
            SELECT Id
            FROM Speaker_Assignment__c
            WHERE Speaker__c = :speakerId
            AND Session__r.Session_Date__c = :sessionDate
            LIMIT 1
        ];

        return existing.isEmpty();
    }


    @AuraEnabled
    public static Id getOrCreateSession(Date sessionDate) {

        if (sessionDate == null) {
            throw new AuraHandledException('Session date is required.');
        }

        if (sessionDate < Date.today()) {
            throw new AuraHandledException('Past dates are not allowed.');
        }

        List<Session__c> sessions = [
            SELECT Id
            FROM Session__c
            WHERE Session_Date__c = :sessionDate
            LIMIT 1
        ];

        if (!sessions.isEmpty()) {
            return sessions[0].Id;
        }

        Session__c newSession = new Session__c(
            Title__c = 'Auto Session ' + sessionDate,
            Session_Date__c = sessionDate
        );
        insert newSession;
        return newSession.Id;
    }

    @AuraEnabled
    public static void createAssignment(Id speakerId, Id sessionId) {

        if (speakerId == null || sessionId == null) {
            throw new AuraHandledException('Speaker and Session are required.');
        }

        insert new Speaker_Assignment__c(
            Speaker__c = speakerId,
            Session__c = sessionId
        );
    }
}