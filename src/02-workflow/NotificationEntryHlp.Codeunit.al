codeunit 83812 "Notification Entry Hlp. WFE"
{
    Permissions =
        tabledata "Approval Entry" = r,
        tabledata "Notification Entry" = rd;

    var
        UserManagement: Codeunit "User Management WFE";

    internal procedure DeleteNotifications(var NotificationEntry: Record "Notification Entry")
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

    internal procedure OnAfterDelete(var NotificationEntry: Record "Notification Entry")
    var
        WorkflowEventLog: Codeunit "Workflow Event Log WFE";
    begin
        WorkflowEventLog.AddEvent(NotificationEntry, "Record Trigger Type WFE"::Delete);
    end;

    internal procedure GetRecordToApprove(NotificationEntry: Record "Notification Entry"): RecordId
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        ApprovalEntry.SetLoadFields("Record ID to Approve");
        if ApprovalEntry.Get(NotificationEntry."Triggered By Record") then
            exit(ApprovalEntry."Record ID to Approve");
    end;

    internal procedure RunAllNotificationDispatcher()
    var
        NotificationEntry: Record "Notification Entry";
    begin
        UserManagement.TestIsApprovalAdministrator();
        Codeunit.Run(Codeunit::"Notification Dispatcher WFE", NotificationEntry);
    end;

    internal procedure RunCurrentNotificationViaDispatcher(var NotificationEntry: Record "Notification Entry")
    var
        DispatchNotificationEntry: Record "Notification Entry";
    begin
        UserManagement.TestIsApprovalAdministrator();
        DispatchNotificationEntry := NotificationEntry;
        DispatchNotificationEntry.SetRecFilter();
        Codeunit.Run(Codeunit::"Notification Dispatcher WFE", DispatchNotificationEntry);
    end;

    internal procedure ShowRecordToApprovevar(Rec: Record "Notification Entry")
    var
        PageManagement: Codeunit "Page Management";
        RecordRef: RecordRef;
        RecordID: Variant;
    begin
        if not RecordRef.Get(RecordID) then
            exit;

        PageManagement.PageRun(RecordRef);
    end;
}