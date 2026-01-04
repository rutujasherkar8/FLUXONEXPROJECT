public class SpeakerAssignmentHandler
{
     public static void preventSpeakerSessionOverlap(List<Speaker_Assignment__c> newSpeakerAssignmentsList, Map<Id, Speaker_Assignment__c> oldSpeakerAssignmentsMap)
     {
         Set<Id> speakerIds = new Set<Id>();
         Set<Id> sessionIds = new Set<Id>();
         
         for(Speaker_Assignment__c sa : newSpeakerAssignmentsList)
         {
             if(sa.Speaker__c != NULL && sa.Session__c != NULL)
             {
                 speakerIds.add(sa.Speaker__c);
                 sessionIds.add(sa.Session__c);
                 
             }
         }
         
         if(speakerIds.isEmpty())
         {
             return;
         }
         
         List<Speaker_Assignment__c> existingAssignments = [SELECT Id, Speaker__c, Session__c FROM Speaker_Assignment__c WHERE Speaker__c IN : speakerIds];
            
          Set<Id> allSessionIds = new Set<Id>();
          allSessionIds.addAll(sessionIds);
         
         for (Speaker_Assignment__c sa : existingAssignments) 
         {
            if (sa.Session__c != NULL) 
            {
                allSessionIds.add(sa.Session__c);
            }
          }
         
          Map<Id, Session__c> sessionMap = new Map<Id, Session__c>([SELECT Id, Session_Date__c, Start_Time__c, End_Time__c FROM Session__c
            WHERE Id IN :allSessionIds]);
         
         
         Map<Id, List<Session__c>> speakerToSessions = new Map<Id, List<Session__c>>();
         
         
          for (Speaker_Assignment__c sa : existingAssignments) 
          {
            if (sessionMap.containsKey(sa.Session__c)) 
            {
                if (!speakerToSessions.containsKey(sa.Speaker__c))
                {
                    speakerToSessions.put(sa.Speaker__c,new List<Session__c>());
                }
                speakerToSessions.get(sa.Speaker__c).add(sessionMap.get(sa.Session__c));    
            }
         }
         
        for (Speaker_Assignment__c sa : newSpeakerAssignmentsList)
        {
            Boolean skipRecord = false;
            
            if (oldSpeakerAssignmentsMap != null && oldSpeakerAssignmentsMap.containsKey(sa.Id))
            {
                if (oldSpeakerAssignmentsMap.get(sa.Id).Session__c == sa.Session__c && oldSpeakerAssignmentsMap.get(sa.Id).Speaker__c == sa.Speaker__c)
                {
                    skipRecord = true;
                }
            }

            if (!skipRecord && sessionMap.containsKey(sa.Session__c)) 
            {
                Session__c newSession = sessionMap.get(sa.Session__c);
                List<Session__c> assignedSessions = speakerToSessions.get(sa.Speaker__c);

                if (assignedSessions != null) 
                {
                    for (Session__c existingSession : assignedSessions) 
                    {
                        if (existingSession.Session_Date__c == newSession.Session_Date__c) 
                        {
                            if(newSession.Start_Time__c < existingSession.End_Time__c && newSession.End_Time__c > existingSession.Start_Time__c)
                            {
                                sa.addError('Speaker is already booked for this time.');
                                break;
                            }
                        }
                    }
                }
            }
        }
    }
}