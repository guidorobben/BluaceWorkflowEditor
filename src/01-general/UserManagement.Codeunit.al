codeunit 83808 "User Management WFE"
{
    Access = Internal;
    Permissions =
        tabledata "Notification Setup" = r,
        tabledata "User Setup" = rimd;

    procedure IsApprovalAdministrator(): Boolean
    var
        UserSetup: Record "User Setup";
    begin
        if not UserSetup.ReadPermission() then
            exit(false);

        UserSetup.SetLoadFields("Approval Administrator");
        if not UserSetup.Get(UserId()) then
            exit(false);

        exit(UserSetup."Approval Administrator");
    end;

    procedure TestIsApprovalAdministrator()
    var
        OnlyApproverAdminErr: Label 'Only a Approval Administrator can run this.';
    begin
        if not IsApprovalAdministrator() then
            Error(OnlyApproverAdminErr);
    end;

    procedure GetUserInfo(var InfoDialog: Codeunit "Info Dialog WFE")
    var
        UserSetup: Record "User Setup";
        HasUserSetupRecord: Boolean;
    begin
        UserSetup.SetLoadFields("Approval Administrator", "Approver ID", "Salespers./Purch. Code", "Unlimited Purchase Approval", "Unlimited Sales Approval", "User ID");
        HasUserSetupRecord := UserSetup.Get(UserId());

        InfoDialog.AddHeader('User Info');
        InfoDialog.Add('User ID', UserId(), "Info Dialog Event Code WFE"::"User Setup");
        InfoDialog.Add('User Setup', HasUserSetupRecord);
        InfoDialog.Add('Approval Administrator', UserSetup."Approval Administrator");
        InfoDialog.Add('Sales Person', UserSetup."Salespers./Purch. Code");
        InfoDialog.Add('Approver ID', UserSetup."Approver ID");
        InfoDialog.Add('Unlimited Purchase', UserSetup."Unlimited Purchase Approval");
        InfoDialog.Add('Unlimited Sales', UserSetup."Unlimited Sales Approval");
        InfoDialog.Add('Notification Setup', HasNotifictionSetup(UserSetup."User ID"));
    end;

    local procedure HasNotifictionSetup(CurrUserID: Code[50]): Boolean
    var
        NotificationSetup: Record "Notification Setup";
    begin
        NotificationSetup.SetRange("User ID", CurrUserID);
        exit(not NotificationSetup.IsEmpty());
    end;

    procedure AddCurrentUserAsApprovalAdmin()
    var
        UserSetup: Record "User Setup";
    begin
        if not UserSetup.Get(UserId()) then begin
            UserSetup.Init();
            UserSetup.Validate("User ID", UserId());
            UserSetup.Insert(true);
        end;

        MakeUserApprovalAdmin(UserSetup."User ID");
    end;

    procedure MakeUserApprovalAdmin(CurrUserID: Code[50])
    var
        UserSetup: Record "User Setup";
    begin
        if not UserSetup.Get(CurrUserID) then
            exit;

        UserSetup.Validate("Unlimited Purchase Approval", true);
        UserSetup.Validate("Unlimited Sales Approval", true);
        UserSetup.Validate("Approval Administrator", true);
        UserSetup.Modify(true);
    end;

    procedure DeleteMyApprovalSetup()
    var
        UserSetup: Record "User Setup";
    begin
        if UserSetup.Get(UserId()) then
            UserSetup.Delete(true);
    end;

    procedure RemoveCurrentUserAsApprovalAdmin()
    var
        UserSetup: Record "User Setup";
    begin
        if not UserSetup.Get(UserId()) then
            exit;

        UserSetup.Validate("Approval Administrator", false);
        UserSetup.Modify(true);
    end;

    procedure TestJobQueuePermissions(UserName: Code[50])
    var
        User: Record User;
        AccessControlFilter: Text;
        MissingTables: Text;
        UserNotFoundErr: Label 'User %1 does not exist.', Comment = '%1 = User name';
        HasJobQueuePermissionsMsg: Label 'User %1 has the permissions that are required to run job queue entries.', Comment = '%1 = User name';
        MissingJobQueuePermissionsMsg: Label 'User %1 does not have the permissions that are required to run job queue entries. Write permission is missing on: %2.', Comment = '%1 = User name, %2 = List of table captions';
    begin
        User.SetRange("User Name", UserName);
        User.SetLoadFields("User Security ID");
        if not User.FindFirst() then
            Error(UserNotFoundErr, UserName);

        AccessControlFilter := GetAccessControlFilter(User."User Security ID");
        AddMissingWritePermission(AccessControlFilter, Database::"Job Queue Entry", MissingTables);
        AddMissingWritePermission(AccessControlFilter, Database::"Job Queue Log Entry", MissingTables);
        AddMissingWritePermission(AccessControlFilter, Database::"Error Message Register", MissingTables);
        AddMissingWritePermission(AccessControlFilter, Database::"Error Message", MissingTables);

        if MissingTables = '' then
            Message(HasJobQueuePermissionsMsg, UserName)
        else
            Message(MissingJobQueuePermissionsMsg, UserName, MissingTables);
    end;

    local procedure GetAccessControlFilter(UserSecurityId: Guid): Text
    var
        TempSecurityGroupMemberBuffer: Record "Security Group Member Buffer";
        SecurityGroup: Codeunit "Security Group";
        FilterTextBuilder: TextBuilder;
    begin
        FilterTextBuilder.Append(Format(UserSecurityId));

        SecurityGroup.GetMembers(TempSecurityGroupMemberBuffer);
        TempSecurityGroupMemberBuffer.SetRange("User Security ID", UserSecurityId);
        if TempSecurityGroupMemberBuffer.FindSet() then
            repeat
                FilterTextBuilder.Append('|');
                FilterTextBuilder.Append(Format(SecurityGroup.GetGroupUserSecurityId(TempSecurityGroupMemberBuffer."Security Group Code")));
            until TempSecurityGroupMemberBuffer.Next() = 0;

        exit(FilterTextBuilder.ToText());
    end;

    local procedure AddMissingWritePermission(AccessControlFilter: Text; TableId: Integer; var MissingTables: Text)
    var
        TableRecordRef: RecordRef;
    begin
        if HasWritePermission(AccessControlFilter, TableId) then
            exit;

        TableRecordRef.Open(TableId);
        if MissingTables <> '' then
            MissingTables += ', ';
        MissingTables += TableRecordRef.Caption();
        TableRecordRef.Close();
    end;

    local procedure HasWritePermission(AccessControlFilter: Text; TableId: Integer): Boolean
    var
        AccessControl: Record "Access Control";
        ExpandedPermission: Record "Expanded Permission";
        CanInsert: Boolean;
        CanModify: Boolean;
        CanDelete: Boolean;
    begin
        ExpandedPermission.SetRange("Object Type", ExpandedPermission."Object Type"::"Table Data");
        ExpandedPermission.SetFilter("Object ID", '%1|%2', 0, TableId);
        ExpandedPermission.SetLoadFields("Insert Permission", "Modify Permission", "Delete Permission");

        AccessControl.SetFilter("User Security ID", AccessControlFilter);
        AccessControl.SetFilter("Company Name", '%1|%2', '', CompanyName());
        AccessControl.SetLoadFields("Role ID", "App ID", Scope);
        if AccessControl.FindSet() then
            repeat
                if AccessControl.Scope = AccessControl.Scope::System then
                    ExpandedPermission.SetRange(Scope, ExpandedPermission.Scope::System)
                else
                    ExpandedPermission.SetRange(Scope, ExpandedPermission.Scope::Tenant);
                ExpandedPermission.SetRange("App ID", AccessControl."App ID");
                ExpandedPermission.SetRange("Role ID", AccessControl."Role ID");
                if ExpandedPermission.FindSet() then
                    repeat
                        CanInsert := CanInsert or (ExpandedPermission."Insert Permission" <> ExpandedPermission."Insert Permission"::" ");
                        CanModify := CanModify or (ExpandedPermission."Modify Permission" <> ExpandedPermission."Modify Permission"::" ");
                        CanDelete := CanDelete or (ExpandedPermission."Delete Permission" <> ExpandedPermission."Delete Permission"::" ");
                    until ExpandedPermission.Next() = 0;
            until AccessControl.Next() = 0;

        exit(CanInsert and CanModify and CanDelete);
    end;
}