codeunit 83800 "Approvals Mgmt Subscr. WFE"
{
    Permissions = tabledata "Workflow Editor Setup WFE" = r;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", OnBeforeCreateApprovalEntryNotification, '', false, false)]
    local procedure OnBeforeCreateApprovalEntryNotification(ApprovalEntry: Record "Approval Entry"; var IsHandled: Boolean; WorkflowStepInstance: Record "Workflow Step Instance")
    var
        WorkflowEditorSetup: Record "Workflow Editor Setup WFE";
    begin
        if not WorkflowEditorSetup.ReadPermission() then
            exit;

        if not WorkflowEditorSetup.Get() then
            exit;

        LogEvent(ApprovalEntry, WorkflowStepInstance);
        DisableMail(WorkflowEditorSetup, IsHandled);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", OnHasOpenApprovalEntriesForCurrentUserOnAfterSetApprovalEntrySetFilters, '', false, false)]
    local procedure OnHasOpenApprovalEntriesForCurrentUserOnAfterSetApprovalEntrySetFilters(var ApprovalEntry: Record "Approval Entry")
    var
        UserManagement: Codeunit "User Management WFE";
    begin
        if UserManagement.IsApprovalAdministrator() then
            ApprovalEntry.Reset(); //NOT complete. When table is empty, this wont work.
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", OnBeforeCheckUserAsApprovalAdministrator, '', false, false)]
    local procedure OnBeforeCheckUserAsApprovalAdministrator(var IsHandled: Boolean)
    var
        WorkflowEditorSetup: Record "Workflow Editor Setup WFE";
    begin
        //FIXME, make into function
        if not WorkflowEditorSetup.ReadPermission() then
            exit;

        if not WorkflowEditorSetup.Get() then
            exit;

        if WorkflowEditorSetup."Allow approving Not Admin" then
            IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", OnBeforeApprovalEntryInsert, '', false, false)]
    local procedure OnBeforeApprovalEntryInsert(var ApprovalEntry: Record "Approval Entry"; ApprovalEntryArgument: Record "Approval Entry"; WorkflowStepArgument: Record "Workflow Step Argument"; ApproverId: Code[50]; var IsHandled: Boolean)
    var
        WorkflowEditorSetup: Record "Workflow Editor Setup WFE";
    begin
        WorkflowEditorSetup.SetLoadFields("Skip Auto. Approve When Approver");
        if not WorkflowEditorSetup.Get() then
            exit;

        if ApprovalEntry.Status = ApprovalEntry.Status::Approved then
            if ApproverId = UserId() then
                if WorkflowEditorSetup."Skip Auto. Approve When Approver" then
                    ApprovalEntry.Status := ApprovalEntry.Status::Created;
    end;

    local procedure DisableMail(var WorkflowEditorSetup: Record "Workflow Editor Setup WFE"; var IsHandled: Boolean)
    begin
        if WorkflowEditorSetup."Disable Mail Notifications" then
            IsHandled := true;
    end;

    local procedure LogEvent(ApprovalEntry: Record "Approval Entry"; WorkflowStepInstance: Record "Workflow Step Instance")
    var
        WorkflowEventLog: Codeunit "Workflow Event Log WFE";
    begin
        WorkflowEventLog.AddEvent(ApprovalEntry, WorkflowStepInstance);
    end;
}