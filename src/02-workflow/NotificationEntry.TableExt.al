tableextension 83804 "Notification Entry WFE" extends "Notification Entry"
{
    var
        NotificationEntryHlpWFE: Codeunit "Notification Entry Hlp. WFE";

    trigger OnAfterInsert()
    begin
        NotificationEntryHlpWFE.OnAfterInsert(Rec);
    end;

    trigger OnAfterDelete()
    begin
        NotificationEntryHlpWFE.OnAfterDelete(Rec);
    end;

    procedure DeleteNotificationsWFE()
    begin
        NotificationEntryHlpWFE.DeleteNotifications(Rec);
    end;

    procedure DeleteNotificationsBeforeWFE()
    begin
        NotificationEntryHlpWFE.DeleteNotificationsBefore(Rec);
    end;

    procedure GetRecordToApproveWFE(): RecordId
    begin
        exit(NotificationEntryHlpWFE.GetRecordToApprove(Rec));
    end;

    procedure GetVendorLedgerEntryStatusWFE(RecordToApprove: RecordId; var IsOpen: Boolean; var OnHold: Code[3])
    begin
        NotificationEntryHlpWFE.GetVendorLedgerEntryStatus(RecordToApprove, IsOpen, OnHold);
    end;

    procedure ShowVendorLedgerEntryWFE(RecordToApprove: RecordId)
    begin
        NotificationEntryHlpWFE.ShowVendorLedgerEntry(RecordToApprove);
    end;

    procedure RunCurrentNotificationViaDispatcherWFE()
    begin
        NotificationEntryHlpWFE.RunCurrentNotificationViaDispatcher(Rec);
    end;

    procedure RunAllNotificationDispatcherWFE()
    begin
        NotificationEntryHlpWFE.RunAllNotificationDispatcher();
    end;

    procedure ShowRecordToApproveWFE()
    begin
        NotificationEntryHlpWFE.ShowRecordToApprovevar(Rec);
    end;

    procedure ShowApprovalUserSetupWFE()
    begin
        NotificationEntryHlpWFE.ShowApprovalUserSetup(Rec);
    end;
}
