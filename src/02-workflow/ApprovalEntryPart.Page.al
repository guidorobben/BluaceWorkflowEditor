page 83806 "Approval Entry Part WFE"
{
    ApplicationArea = All;
    Caption = 'Approval Entry';
    PageType = CardPart;
    Permissions =
        tabledata "Approval Entry" = rimd,
        tabledata "Job Queue Entry" = r,
        tabledata "Notification Entry" = r,
        tabledata "Overdue Approval Entry" = r,
        tabledata "Sent Notification Entry" = r,
        tabledata "User Setup" = r;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Document)
            {
                Caption = 'Document';

                field(ApprovalStatus; ApprovalStatus)
                {
                    Caption = 'Approval Status';
                    ToolTip = 'Specifies the approval status for the entry.';

                    trigger OnDrillDown()
                    var
                        ApprovalEntry: Record "Approval Entry";
                        PageManagement: Codeunit "Page Management";
                    begin
                        if GetApprovalEntry(CurrNotificationEntry, ApprovalEntry) then
                            PageManagement.PageRun(ApprovalEntry);
                    end;
                }
                field(RecordToApprove; Format(RecordToApprove))
                {
                    Caption = 'Record to Approve';
                    ToolTip = 'Specifies the value of the Record ID to Approve field.';

                    trigger OnDrillDown()
                    var
                        PageManagement: Codeunit "Page Management";
                    begin
                        PageManagement.PageRun(RecordToApprove);
                    end;
                }
                field(VendorLedgerEntryOpenControl; VendorLedgerEntryOpen)
                {
                    Caption = 'Open';
                    ToolTip = 'Specifies whether the vendor ledger entry of the record to approve is open. No when the record to approve has no vendor ledger entry.';

                    trigger OnDrillDown()
                    begin
                        CurrNotificationEntry.ShowVendorLedgerEntryWFE(RecordToApprove);
                    end;
                }
                field(VendorLedgerEntryOnHoldControl; VendorLedgerEntryOnHold)
                {
                    Caption = 'On Hold';
                    ToolTip = 'Specifies the on hold code of the vendor ledger entry of the record to approve.';

                    trigger OnDrillDown()
                    begin
                        CurrNotificationEntry.ShowVendorLedgerEntryWFE(RecordToApprove);
                    end;
                }
                // field(JobQueueEntryNotificationCountControl; JobQueueEntryNotificationCount)
                // {
                //     Caption = 'Job Queue Entries';
                // }
                // field(PostedNotificationEntries; SendNotificationEntries)
                // {
                //     Caption = 'Posted Notification Entries';
                // }
            }
            group(General)
            {
                Caption = 'User';

                field(RecipientUserIDControl; CurrNotificationEntry."Recipient User ID")
                {
                    Caption = 'Recipient User ID';
                    ToolTip = 'Specifies the user who receives the notification.';

                    trigger OnDrillDown()
                    begin
                        CurrNotificationEntry.ShowApprovalUserSetupWFE();
                    end;
                }
                field(RecipientEmailAddressControl; RecipientEmailAddress)
                {
                    Caption = 'Recipient Email Address';
                    ToolTip = 'Specifies the email address of the user who receives the notification, from the user setup.';
                }
            }
        }
    }

    var
        CurrNotificationEntry: Record "Notification Entry";
        RecordToApprove: RecordId;
        ApprovalStatus: Enum "Approval Status";
        VendorLedgerEntryOpen: Boolean;
        VendorLedgerEntryOnHold: Code[3];
        // JobQueueEntryNotificationCount: Integer;
        // SendNotificationEntries: Integer;
        RecipientEmailAddress: Text;

    trigger OnAfterGetCurrRecord()
    begin
        GetData();
    end;

    procedure GetData()
    begin
        GetRecipientEmailAddress();
        // JobQueueEntryNotificationCount := NotificationJobQueueEntriesCount();
        // SendNotificationEntries := SendNotificationCount();
    end;

    local procedure GetRecipientEmailAddress()
    var
        UserSetup: Record "User Setup";
    begin
        UserSetup.SetLoadFields("E-Mail");
        if not UserSetup.Get(CurrNotificationEntry."Recipient User ID") then
            Clear(UserSetup);

        RecipientEmailAddress := UserSetup."E-Mail";
    end;

    procedure SetNotificationEntry(NotificationEntry: Record "Notification Entry")
    var
        ApprovalEntry: Record "Approval Entry";
        OverdueApprovalEntry: Record "Overdue Approval Entry";
        UserManagement: Codeunit "User Management WFE";
        FoundRecord: Boolean;
    begin
        if not UserManagement.IsApprovalAdministrator() then
            exit;

        CurrNotificationEntry := NotificationEntry;
        case NotificationEntry.Type of
            NotificationEntry.Type::Approval:
                if GetApprovalEntry(NotificationEntry, ApprovalEntry) then begin
                    FoundRecord := true;
                    ApprovalStatus := ApprovalEntry.Status;
                    RecordToApprove := ApprovalEntry."Record ID to Approve";
                end;
            NotificationEntry.Type::"New Record":
                begin
                    RecordToApprove := NotificationEntry."Triggered By Record";
                    FoundRecord := true;
                end;
            NotificationEntry.Type::Overdue:
                if GetOverdueApprovalEntry(NotificationEntry, OverdueApprovalEntry) then begin
                    FoundRecord := true;
                    ApprovalStatus := ApprovalStatus::" ";
                    RecordToApprove := OverdueApprovalEntry."Record ID to Approve";
                end;
        end;

        if not FoundRecord then
            ClearData();
        CurrNotificationEntry.GetVendorLedgerEntryStatusWFE(RecordToApprove, VendorLedgerEntryOpen, VendorLedgerEntryOnHold);
        CurrPage.Update(false);
    end;

    local procedure GetApprovalEntry(var NotificationEntry: Record "Notification Entry"; var ApprovalEntry: Record "Approval Entry"): Boolean
    begin
        exit(ApprovalEntry.Get(NotificationEntry."Triggered By Record"));
    end;


    local procedure GetOverdueApprovalEntry(var NotificationEntry: Record "Notification Entry"; var OverdueApprovalEntry: Record "Overdue Approval Entry"): Boolean
    begin
        exit(OverdueApprovalEntry.Get(NotificationEntry."Triggered By Record"));
    end;


    // local procedure NotificationJobQueueEntriesCount(): Integer
    // var
    //     JobQueueEntry: Record "Job Queue Entry";
    // begin
    //     JobQueueEntry.SetRange("Object Type to Run", JobQueueEntry."Object Type to Run"::Codeunit);
    //     JobQueueEntry.SetRange("Object ID to Run", Codeunit::"Notification Entry Dispatcher");
    //     JobQueueEntry.SetRange("User ID", CurrNotificationEntry."Created By");
    //     exit(JobQueueEntry.Count());
    // end;

    // local procedure SendNotificationCount(): Integer
    // var
    //     SentNotificationEntry: Record "Sent Notification Entry";
    // begin
    //     SentNotificationEntry.SetRange("Recipient User ID", CurrNotificationEntry."Recipient User ID");
    //     exit(SentNotificationEntry.Count());
    // end;

    local procedure ClearData()
    begin
        ApprovalStatus := ApprovalStatus::" ";
        RecipientEmailAddress := '';
        VendorLedgerEntryOpen := false;
        VendorLedgerEntryOnHold := '';
        // JobQueueEntryNotificationCount := 0;
        // SendNotificationEntries := 0;
        Clear(RecordToApprove);
    end;
}