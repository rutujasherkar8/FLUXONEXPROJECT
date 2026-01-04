import { LightningElement, wire, track } from 'lwc';
import { subscribe, MessageContext } from 'lightning/messageService';
import SPEAKER_SELECTED from '@salesforce/messageChannel/SpeakerSelected__c';

import getBookedDates from '@salesforce/apex/SpeakerController.getBookedDates';
import checkAvailability from '@salesforce/apex/SpeakerController.checkAvailability';
import getOrCreateSession from '@salesforce/apex/SpeakerController.getOrCreateSession';
import createAssignment from '@salesforce/apex/SpeakerController.createAssignment';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class BookSession extends LightningElement {

    @track speaker;
    selectedDate;
    bookedDates = [];
    canCreate = false;
    isSaving = false;

    @wire(MessageContext)
    messageContext;

    connectedCallback() 
    {
        subscribe(this.messageContext, SPEAKER_SELECTED, (message) => {
            this.speaker = message.speaker;
            this.selectedDate = null;
            this.canCreate = false;
            this.loadBookedDates();
        });
    }

    get today() {
        return new Date().toISOString().split('T')[0];
    }

    get disableCreate() {
        return !this.canCreate || this.isSaving;
    }


    loadBookedDates() {
        if (!this.speaker) return;

        getBookedDates({ speakerId: this.speaker.Id })
            .then(result => {
                this.bookedDates = result;
            });
    }

   
    handleDateChange(event) {
        this.selectedDate = event.target.value;
        this.canCreate = false;

        if (!this.selectedDate) return;

       
        if (this.bookedDates.includes(this.selectedDate)) {
            this.showToast(
                'Error',
                'Slot is already booked, try another date',
                'error'
            );
            return;
        }

        checkAvailability({
            speakerId: this.speaker.Id,
            sessionDate: this.selectedDate
        })
        .then(isAvailable => {
            this.canCreate = isAvailable;
            if (!isAvailable) {
                this.showToast(
                    'Error',
                    'Slot is already booked, try another date',
                    'error'
                );
            }
        })
        .catch(error => {
            this.showToast('Error', error.body.message, 'error');
        });
    }

    
    handleCreate() {
        if (this.isSaving) return;
        this.isSaving = true;

        getOrCreateSession({ sessionDate: this.selectedDate })
            .then(sessionId => {
                return createAssignment({
                    speakerId: this.speaker.Id,
                    sessionId: sessionId
                });
            })
            .then(() => {
                this.showToast(
                    'Success',
                    'Assignment created successfully',
                    'success'
                );
                this.canCreate = false;
                this.loadBookedDates();
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            })
            .finally(() => {
                this.isSaving = false;
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({ title, message, variant })
        );
    }
}
