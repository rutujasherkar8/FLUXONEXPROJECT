import { LightningElement, track } from 'lwc';
import searchSpeakers from
    '@salesforce/apex/SpeakerController.searchSpeakers';

export default class SpeakerSearch extends LightningElement {

    @track nameKey = '';
    @track speciality = 'None';
    @track speakers = [];

    specialityOptions = [
        { label: 'None', value: 'None' },
        { label: 'Apex', value: 'Apex' },
        { label: 'LWC', value: 'LWC' },
        { label: 'Integrations', value: 'Integrations' },
        { label: 'Architecture', value: 'Architecture' }
    ];

    handleNameChange(event) {
        this.nameKey = event.target.value;
    }

    handleSpecialityChange(event) {
        this.speciality = event.target.value;
    }

    handleSearch() {
        searchSpeakers({
            nameKey: this.nameKey,
            speciality: this.speciality
        })
        .then(result => {
            this.speakers = result;
        })
        .catch(error => {
            console.error('Search Error:', error);
            this.speakers = [];
        });
    }
}
