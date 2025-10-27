/*Class Name   : SanctionScreeningCompanyRequest
* Description  : Wrapper class for Sanction Screening Company Request
* Reference    : TSO-2837
* Created Date : 1th Oct,2025
* Author       : Ivan Kozak
***************************************************************/

public class SanctionScreeningCompanyRequest {
    public List<GridInquiry> gridInquiries { get; set; }

    public class GridInquiry {
        public String portfolioMonitoring { get; set; }
        public String portfolioMonitoringActionIfDuplicate { get; set; }
        public String searchActionIfDuplicate { get; set; }
        public String loadOnly { get; set; }
        public String globalSearch { get; set; }
        public String reporting { get; set; }
        public String tracking { get; set; }
        public GridOrgPartyInfo gridOrgPartyInfo { get; set; }
    }

    public class GridOrgPartyInfo {
        public GridOrgData gridOrgData { get; set; }
    }

    public class GridOrgData {
        public OrgName orgName { get; set; }
        public GridContact gridContact { get; set; }
    }

    public class OrgName {
        public String name { get; set; }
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
}