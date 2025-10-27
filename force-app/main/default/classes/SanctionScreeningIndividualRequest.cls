/*Class Name   : SanctionScreeningIndividualRequest
* Description  : Wrapper class for Sanction Screening Individual Request
* Reference    : TSO-2837
* Created Date : 1th Oct,2025
* Author       : Ivan Kozak
***************************************************************/

public class SanctionScreeningIndividualRequest {
    public List<GridInquiry> gridInquiries { get; set; }

    public class GridInquiry {
        public String portfolioMonitoring { get; set; }
        public String portfolioMonitoringActionIfDuplicate { get; set; }
        public String searchActionIfDuplicate { get; set; }
        public String globalsearch { get; set; }
        public String reporting { get; set; }
        public String tracking { get; set; }
        public GridPersonPartyInfo gridPersonPartyInfo { get; set; }
        public String note { get; set; }
    }

    public class GridPersonPartyInfo {
        public String birthDt { get; set; }
        public String sex { get; set; }
        public GridPersonData gridPersonData { get; set; }
        public PartyContext partyContext { get; set; }
    }

    public class GridPersonData {
        public PersonName personName { get; set; }
        public GridContact gridContact { get; set; }
    }

    public class PersonName {
        public String fullName { get; set; }
    }

    public class GridContact {
        public List<Address> addresses { get; set; }
    }

    public class Address {
        public String addr1 { get; set; }
        public String city { get; set; }
        public String stateProv { get; set; }
        public String postalCode { get; set; }
        public CountryCode countryCode { get; set; }
    }

    public class CountryCode {
        public String countryCodeValue { get; set; }
    }

    public class PartyContext {
        public String note { get; set; }
    }
}