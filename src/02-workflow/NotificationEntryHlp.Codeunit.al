codeunit 83812 "Notification Entry Hlp. WFE"
{
    Access = Internal;
    Permissions =
        tabledata "Approval Entry" = r,
        tabledata "Notification Entry" = rd,
        tabledata "Purch. Cr. Memo Hdr." = r,
        tabledata "Purch. Inv. Header" = r,
        tabledata "Vendor Ledger Entry" = r;

    var
        UserManagement: Codeunit "User Management WFE";

    procedure DeleteNotifications(var NotificationEntry: Record "Notification Entry")
    begin
        UserManagement.TestIsApprovalAdministrator();
        NotificationEntry.DeleteAll(true);
    end;

    procedure DeleteNotificationsBefore(var NotificationEntry: Record "Notification Entry")
    var
        NotificationEntryToDelete: Record "Notification Entry";
        ConfirmManagement: Codeunit "Confirm Management";
        DeleteNotificationsBeforeQst: Label 'Do you want to delete %1 notification entries created before %2?', Comment = '%1 = Number of entries, %2 = Created date-time of the selected notification entry';
    begin
        UserManagement.TestIsApprovalAdministrator();
        NotificationEntryToDelete.CopyFilters(NotificationEntry);
        NotificationEntryToDelete.SetFilter("Created Date-Time", '<%1', NotificationEntry."Created Date-Time");
        if NotificationEntryToDelete.IsEmpty() then
            exit;

        if not ConfirmManagement.GetResponseOrDefault(StrSubstNo(DeleteNotificationsBeforeQst, NotificationEntryToDelete.Count(), NotificationEntry."Created Date-Time"), false) then
            exit;

        DeleteNotificationsInBatches(NotificationEntryToDelete);
    end;

    local procedure DeleteNotificationsInBatches(var NotificationEntryToDelete: Record "Notification Entry")
    var
        DeletedCount: Integer;
    begin
        if not NotificationEntryToDelete.FindSet() then
            exit;

        repeat
            NotificationEntryToDelete.Delete(true);
            DeletedCount += 1;
            if DeletedCount mod GetDeleteBatchSize() = 0 then
                // Keeps the transaction and its locks small, and keeps the deleted batches when a later batch fails.
                Commit();
        until NotificationEntryToDelete.Next() = 0;
    end;

    local procedure GetDeleteBatchSize(): Integer
    begin
        exit(1000);
    end;

    procedure OnAfterInsert(var NotificationEntry: Record "Notification Entry")
    var
        WorkflowEventLog: Codeunit "Workflow Event Log WFE";
    begin
        WorkflowEventLog.AddEvent(NotificationEntry, "Record Trigger Type WFE"::Insert);
    end;

    procedure OnAfterDelete(var NotificationEntry: Record "Notification Entry")
    var
        WorkflowEventLog: Codeunit "Workflow Event Log WFE";
    begin
        WorkflowEventLog.AddEvent(NotificationEntry, "Record Trigger Type WFE"::Delete);
    end;

#pragma warning disable PC0038
    procedure GetRecordToApprove(NotificationEntry: Record "Notification Entry"): RecordId
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        ApprovalEntry.SetLoadFields("Record ID to Approve");
        if ApprovalEntry.Get(NotificationEntry."Triggered By Record") then
            exit(ApprovalEntry."Record ID to Approve");
    end;
#pragma warning restore PC0038

    procedure GetVendorLedgerEntryStatus(RecordToApprove: RecordId; var IsOpen: Boolean; var OnHold: Code[3])
    var
        VendorLedgerEntry: Record "Vendor Ledger Entry";
        VendorLedgerEntryNo: Integer;
    begin
        IsOpen := false;
        OnHold := '';

        VendorLedgerEntryNo := GetVendorLedgerEntryNo(RecordToApprove);
        if VendorLedgerEntryNo = 0 then
            exit;

        VendorLedgerEntry.SetLoadFields(Open, "On Hold");
        if not VendorLedgerEntry.Get(VendorLedgerEntryNo) then
            exit;

        IsOpen := VendorLedgerEntry.Open;
        OnHold := VendorLedgerEntry."On Hold";
    end;

    procedure ShowVendorLedgerEntry(RecordToApprove: RecordId)
    var
        VendorLedgerEntry: Record "Vendor Ledger Entry";
        VendorLedgerEntryNo: Integer;
    begin
        VendorLedgerEntryNo := GetVendorLedgerEntryNo(RecordToApprove);
        if VendorLedgerEntryNo = 0 then
            exit;

        VendorLedgerEntry.SetRange("Entry No.", VendorLedgerEntryNo);
        Page.Run(Page::"Vendor Ledger Entries", VendorLedgerEntry);
    end;

    local procedure GetVendorLedgerEntryNo(RecordToApprove: RecordId): Integer
    var
        PurchCrMemoHdr: Record "Purch. Cr. Memo Hdr.";
        PurchInvHeader: Record "Purch. Inv. Header";
        VendorLedgerEntry: Record "Vendor Ledger Entry";
    begin
        case RecordToApprove.TableNo() of
            Database::"Purch. Inv. Header":
                begin
                    PurchInvHeader.SetLoadFields("Vendor Ledger Entry No.");
                    if PurchInvHeader.Get(RecordToApprove) then
                        exit(PurchInvHeader."Vendor Ledger Entry No.");
                end;
            Database::"Purch. Cr. Memo Hdr.":
                begin
                    PurchCrMemoHdr.SetLoadFields("Vendor Ledger Entry No.");
                    if PurchCrMemoHdr.Get(RecordToApprove) then
                        exit(PurchCrMemoHdr."Vendor Ledger Entry No.");
                end;
            Database::"Vendor Ledger Entry":
                begin
                    VendorLedgerEntry.SetLoadFields("Entry No.");
                    if VendorLedgerEntry.Get(RecordToApprove) then
                        exit(VendorLedgerEntry."Entry No.");
                end;
        end;

        exit(0);
    end;

    procedure RunAllNotificationDispatcher()
    var
        NotificationEntry: Record "Notification Entry";
    begin
        UserManagement.TestIsApprovalAdministrator();
        Codeunit.Run(Codeunit::"Notification Dispatcher WFE", NotificationEntry);
    end;

    procedure RunCurrentNotificationViaDispatcher(var NotificationEntry: Record "Notification Entry")
    var
        DispatchNotificationEntry: Record "Notification Entry";
    begin
        UserManagement.TestIsApprovalAdministrator();
        DispatchNotificationEntry := NotificationEntry;
        DispatchNotificationEntry.SetRecFilter();
        Codeunit.Run(Codeunit::"Notification Dispatcher WFE", DispatchNotificationEntry);
    end;

    procedure ShowRecordToApprovevar(Rec: Record "Notification Entry")
    var
        PageManagement: Codeunit "Page Management";
        RecordRef: RecordRef;
    begin
        if not RecordRef.Get(Rec.RecordId()) then
            exit;

        PageManagement.PageRun(RecordRef);
    end;

    procedure ShowApprovalUserSetup(NotificationEntry: Record "Notification Entry")
    var
        UserSetup: Record "User Setup";
        ApprovalUserSetup: Page "Approval User Setup";
    begin
        UserSetup.SetRange("User ID", NotificationEntry."Recipient User ID");
        ApprovalUserSetup.SetTableView(UserSetup);
        ApprovalUserSetup.Run();
    end;
}