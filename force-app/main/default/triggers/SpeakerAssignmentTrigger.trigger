trigger SpeakerAssignmentTrigger on Speaker_Assignment__c (before insert,before update) 
{
	if(Trigger.isBefore)
    {
        if(Trigger.isInsert)
        {
            SpeakerAssignmentHandler.preventSpeakerSessionOverlap(Trigger.New,NULL);
        }
        if(Trigger.isUpdate)
        {
            SpeakerAssignmentHandler.preventSpeakerSessionOverlap(Trigger.New,Trigger.oldMap);
        }
    }
}