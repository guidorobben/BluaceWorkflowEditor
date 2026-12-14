tableextension 83805 "Purch. Inv. Header WFE" extends "Purch. Inv. Header"
{
    var
        PurchInvHeaderHelperWFE: Codeunit "Purch. Inv. Header Helper WFE";

    procedure ShowApprovalInfoWFE()
    begin
        PurchInvHeaderHelperWFE.ShowApprovalInfo(Rec);
    end;

    procedure OpenApprovalsWFE()
    begin
        PurchInvHeaderHelperWFE.OpenApprovals(Rec)
    end;

    procedure OpenRestrictedRecordWFE()
    begin
        PurchInvHeaderHelperWFE.OpenRestrictedRecord(Rec);
    end;

    procedure RestrictRecordUsageWFE()
    begin
        PurchInvHeaderHelperWFE.RestrictRecordUsage(xRec, 'Manual restriction by user');
    end;

    procedure OpenVendorLedgerEntriesWFE()
    begin
        PurchInvHeaderHelperWFE.OpenVendorLedgerEntries(Rec);
    end;
}