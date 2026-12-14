codeunit 83815 "Purch. Inv. Header Helper WFE"
{
    Access = Internal;
    Permissions =
        tabledata "Purch. Inv. Header" = rm,
        tabledata "Restricted Record" = r,
        tabledata "User Setup" = r,
        tabledata "Vendor Ledger Entry" = r,
        tabledata Workflow = r,
        tabledata "Workflow Editor Setup WFE" = r,
        tabledata "Workflow Step Instance" = r;

    procedure AllowRecordUsage(var PurchInvHeader: Record "Purch. Inv. Header")
    var
        RecordRestrictionMgt: Codeunit "Record Restriction Mgt.";
    begin
        TestIsApprovalAdministrator();
        RecordRestrictionMgt.AllowRecordUsage(PurchInvHeader);
    end;

    // procedure RestrictRecordUsage(var PurchInvHeader: Record "Purch. Inv. Header")
    // begin
    //     RestrictRecordUsage(PurchInvHeader, '');
    // end;

    procedure RestrictRecordUsage(var PurchInvHeader: Record "Purch. Inv. Header"; RestrictionDetails: Text)
    var
        RecordRestrictionMgt: Codeunit "Record Restriction Mgt.";
    begin
        TestIsApprovalAdministrator();
        RecordRestrictionMgt.RestrictRecordUsage(PurchInvHeader, RestrictionDetails);
    end;

    local procedure TestIsApprovalAdministrator()
    var
        UserManagement: Codeunit "User Management WFE";
    begin
        UserManagement.TestIsApprovalAdministrator();
    end;

    procedure ShowApprovalInfo(PurchInvHeader: Record "Purch. Inv. Header")
    var
        Workflow: Record Workflow;
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        InfoDialog: Codeunit "Info Dialog WFE";
        RecordInfo: Codeunit "Record Info WFE";
        RestrictionMgt: Codeunit "Restriction Mgt. WFE";
        UserManagement: Codeunit "User Management WFE";
    begin
        if PurchInvHeader."No." = '' then
            exit;

        RecordInfo.Initialize();
        RecordInfo.SourceRecord(PurchInvHeader);

        InfoDialog.Initialize();
        InfoDialog.RecordInfo(RecordInfo);
        InfoDialog.SetCaption('Approval');
        UserManagement.GetUserInfo(InfoDialog);
        InfoDialog.AddHeader('Purchase Info');
        InfoDialog.Add('OpenApprovalEntriesExist', ApprovalsMgmt.HasOpenApprovalEntries(PurchInvHeader.RecordId()));
        InfoDialog.Add('OpenApprovalEntriesExistForCurrUser', ApprovalsMgmt.HasOpenApprovalEntriesForCurrentUser(PurchInvHeader.RecordId()));
        InfoDialog.Add('CanCancelApprovalForRecord', ApprovalsMgmt.CanCancelApprovalForRecord(PurchInvHeader.RecordId()));
        Workflow.GetWorkflowInfoWFE(PurchInvHeader.RecordId(), InfoDialog);

        InfoDialog.AddHeader('Purchase Invoice');
        InfoDialog.Add('Record Restriction', RestrictionMgt.RecordHasUsageRestrictions(PurchInvHeader), "Info Dialog Event Code WFE"::"Record Restriction");
        InfoDialog.Add('Vendor Ledger Entries', VendorLedgerEntryCount(PurchInvHeader), "Info Dialog Event Code WFE"::"Vendor Ledger Entries");
        InfoDialog.Add('Vendor Ledger Entries On Hold', VendorLedgerEntryOnHold(PurchInvHeader), "Info Dialog Event Code WFE"::"Vendor Ledger Entries");

        InfoDialog.OpenInfoDialog();
    end;

    procedure OpenApprovals(var PurchInvHeader: Record "Purch. Inv. Header")
    var
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
    begin
        ApprovalsMgmt.RunWorkflowEntriesPage(PurchInvHeader.RecordId(), Database::"Purch. Inv. Header", Enum::"Approval Document Type"::Invoice, PurchInvHeader."No.");
    end;

    procedure SetStatusToOpen(var PurchInvHeader: Record "Purch. Inv. Header")
    begin
        SetStatusTo(PurchInvHeader, "Purchase Document Status"::Open);
    end;

    procedure SetStatusToPendingApproval(var PurchInvHeader: Record "Purch. Inv. Header")
    begin
        SetStatusTo(PurchInvHeader, "Purchase Document Status"::"Pending Approval");
    end;

    procedure SetStatusToPendingPrepayment(var PurchInvHeader: Record "Purch. Inv. Header")
    begin
        SetStatusTo(PurchInvHeader, "Purchase Document Status"::"Pending Prepayment");
    end;

    procedure SetStatusToReleased(var PurchInvHeader: Record "Purch. Inv. Header")
    begin
        SetStatusTo(PurchInvHeader, "Purchase Document Status"::Released);
    end;

    procedure SetStatusTo(var PurchInvHeader: Record "Purch. Inv. Header"; PurchaseDocumentStatus: Enum "Purchase Document Status")
    var
        WorkflowEditorSetup: Record "Workflow Editor Setup WFE";
        PurchInvHeaderRecordRef: RecordRef;
        StatusFieldRef: FieldRef;
    begin
        TestIsApprovalAdministrator();

        if not WorkflowEditorSetup.ReadPermission() then
            exit;

        WorkflowEditorSetup.SetLoadFields("Posted Purch. Inv. Status ID");
        if not WorkflowEditorSetup.Get() then
            Clear(WorkflowEditorSetup);

        WorkflowEditorSetup.TestField("Posted Purch. Inv. Status ID");

        PurchInvHeaderRecordRef.GetTable(PurchInvHeader);
        StatusFieldRef := PurchInvHeaderRecordRef.Field(WorkflowEditorSetup."Posted Purch. Inv. Status ID");

        case PurchaseDocumentStatus of
            PurchaseDocumentStatus::Open: //0
                StatusFieldRef.Value(0);
            PurchaseDocumentStatus::Released: //1
                StatusFieldRef.Value(1);
            PurchaseDocumentStatus::"Pending Approval": //2
                StatusFieldRef.Value(2);
            PurchaseDocumentStatus::"Pending Prepayment": //3
                StatusFieldRef.Value(3);
        end;

        PurchInvHeaderRecordRef.Modify(false);
    end;

    procedure OpenRestrictedRecord(var PurchInvHeader: Record "Purch. Inv. Header")
    var
        RestrictedRecord: Record "Restricted Record";
    begin
        RestrictedRecord.SetRange("Record ID", PurchInvHeader.RecordId());
        Page.Run(Page::"Restricted Records", RestrictedRecord);
    end;

    local procedure VendorLedgerEntryCount(var PurchInvHeader: Record "Purch. Inv. Header"): Integer
    var
        VendorLedgerEntry: Record "Vendor Ledger Entry";
    begin
        VendorLedgerEntry.SetCurrentKey("Vendor No.", "Posting Date", "Currency Code");
        VendorLedgerEntry.SetRange("Document No.", PurchInvHeader."No.");
        VendorLedgerEntry.SetRange("Posting Date", PurchInvHeader."Posting Date");
        exit(VendorLedgerEntry.Count());
    end;

    local procedure VendorLedgerEntryOnHold(var PurchInvHeader: Record "Purch. Inv. Header") OnHold: Code[3]
    var
        VendorLedgerEntry: Record "Vendor Ledger Entry";
    begin
        OnHold := '';

        VendorLedgerEntry.SetLoadFields("On Hold");
        if VendorLedgerEntry.Get(PurchInvHeader."Vendor Ledger Entry No.") then
            exit(VendorLedgerEntry."On Hold");
    end;

    procedure OpenVendorLedgerEntries(var PurchInvHeader: Record "Purch. Inv. Header")
    var
        VendorLedgerEntry: Record "Vendor Ledger Entry";
        PageManagement: Codeunit "Page Management";
    begin
        VendorLedgerEntry.SetCurrentKey("Vendor No.", "Posting Date", "Currency Code");
        VendorLedgerEntry.SetRange("Document No.", PurchInvHeader."No.");
        VendorLedgerEntry.SetRange("Posting Date", PurchInvHeader."Posting Date");
        PageManagement.PageRunList(VendorLedgerEntry);
    end;
}
