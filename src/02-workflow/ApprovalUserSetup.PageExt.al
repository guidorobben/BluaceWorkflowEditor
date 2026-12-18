pageextension 83811 "Approval User Setup WFE" extends "Approval User Setup"
{
    layout
    {
        addlast(factboxes)
        {
            part("Notification Setup Part WFE"; "Notification Setup Part WFE")
            {
                ApplicationArea = All;
                SubPageLink = "User ID" = field("User ID");
            }
        }
    }

    actions
    {
        addlast(processing)
        {
            group(WorkFlowEditorWFE)
            {
                Caption = 'WorkFlow Editor';
                Image = Workflow;

                action(AddUserAsApprovalAdminWFE)
                {
                    ApplicationArea = All;
                    Caption = 'Add ME as Approval Admin';
                    Image = UserSetup;

                    trigger OnAction()
                    var
                        UserManagement: Codeunit "User Management WFE";
                    begin
                        UserManagement.AddCurrentUserAsApprovalAdmin();
                    end;
                }
                action(DeleteUserAsApprovalAdminWFE)
                {
                    ApplicationArea = All;
                    Caption = 'Remove ME as Approval Admin';
                    Image = UserSetup;

                    trigger OnAction()
                    var
                        UserManagement: Codeunit "User Management WFE";
                    begin
                        UserManagement.RemoveCurrentUserAsApprovalAdmin();
                    end;
                }
                action(DeleteApprovalUserSetupWFE)
                {
                    ApplicationArea = All;
                    Caption = 'Delete My Approval Setup';
                    Image = UserSetup;

                    trigger OnAction()
                    var
                        UserManagement: Codeunit "User Management WFE";
                    begin
                        UserManagement.DeleteMyApprovalSetup();
                    end;
                }
                action(TestJobQueuePermissionsWFE)
                {
                    ApplicationArea = All;
                    Caption = 'Test My Job Queue Permissions';
                    Image = Permission;
                    ToolTip = 'Checks whether you have the permissions that are required to run job queue entries.';

                    trigger OnAction()
                    var
                        UserManagement: Codeunit "User Management WFE";
                    begin
                        UserManagement.TestJobQueuePermissions();
                    end;
                }
            }
        }

        addlast(Category_Process)
        {
            group(UserWFE_Promoted)
            {
                ShowAs = SplitButton;

                actionref(AddUserAsApprovalAdminWPEWFE_Promoted; AddUserAsApprovalAdminWFE) { }
                actionref(DeleteUserAsApprovalAdminWFE_Promoted; DeleteUserAsApprovalAdminWFE) { }
                actionref(DeleteApprovalUserSetupWFE_Promoted; DeleteApprovalUserSetupWFE) { }
                actionref(TestJobQueuePermissionsWFE_Promoted; TestJobQueuePermissionsWFE) { }
            }
        }
    }
}