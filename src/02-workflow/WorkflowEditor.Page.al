page 83805 "Workflow Editor WFE"
{
    ApplicationArea = All;
    Caption = 'Workflow Editor';
    CardPageId = Workflow;
    PageType = List;
    SourceTable = Workflow;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Code; Rec.Code)
                {
                    ToolTip = 'Specifies the workflow.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the description of the workflow.';
                }
                field(Category; Rec.Category)
                {
                    ToolTip = 'Specifies the category that the workflow belongs to.';
                }
                field(Enabled; Rec.Enabled)
                {
                    ToolTip = 'Specifies that the workflow will start when the event in the first entry-point workflow step occurs.';
                }
                field(Template; Rec.Template)
                {
                    ToolTip = 'Specifies if the workflow is a template.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ToggleEnabled)
            {
                Caption = 'Toggel Enable';
                Image = ToggleBreakpoint;

                trigger OnAction()
                begin
                    Rec.ToggleEnableWorkflowWFE();
                end;
            }
            action(DeleteWorkflow)
            {
                Caption = 'Delete Workflow';
                Image = Delete;

                trigger OnAction()
                begin
                    WorkFlowDelete();
                end;
            }
        }
        area(Navigation)
        {
            group(WorkFlowsGroup)
            {
                Caption = 'Workflow';

                action(OpenWorkflows)
                {
                    Caption = 'Workflows';
                    Image = Workflow;
                    RunObject = page Workflows;
                }
                action(OpenWorkflowTemplates)
                {
                    Caption = 'Workflow Templates';
                    Image = Workflow;
                    RunObject = page "Workflow Templates";
                }
                action(WorkflowList)
                {
                    Caption = 'Workflow List';
                    Image = Workflow;
                    RunObject = page "Workflow List WFE";
                }
                action(WorkflowStepEditor)
                {
                    Caption = 'Workflow Step Editor';
                    Image = Edit;
                    RunObject = page "Workflow Step Editor WFE";
                    RunPageLink = "Workflow Code" = field(Code);
                }
                action(WorkflowSteps)
                {
                    Caption = 'Workflow Steps';
                    Image = Table;
                    RunObject = page "Workflow Steps WFE";
                }
                action(WorkflowStepArguments)
                {
                    Caption = 'Workflow Step Arguments';
                    Image = Table;
                    RunObject = page "Workflow Step Arguments WFE";
                }
                action(WorkflowEvents)
                {
                    Caption = 'Workflow Events';
                    Image = List;
                    RunObject = page "Workflow Events WFE";
                }
                action(WorkflowResponses)
                {
                    Caption = 'Workflow Responses';
                    Image = List;
                    RunObject = page "Workflow Responses WFE";
                }
                action(WorkflowTableRelations)
                {
                    Caption = 'Workflow Table Relations';
                    Image = List;
                    RunObject = page "Workflow - Table Relations";
                }
                action(WFEventResponseCombi)
                {
                    Caption = 'Workflow Event/Response Combinations Matrix';
                    Image = List;
                    RunObject = page "WF Event/Response Combinations";
                }
                action(WFEventResponseCombiList)
                {
                    Caption = 'Workflow Event/Response Combinations List';
                    Image = List;
                    RunObject = page "WF Event/Response Combi. WFE";
                }
                action(WorkflowDefinitions)
                {
                    Caption = 'Workflow Definitions';
                    Image = List;
                    RunObject = query "Workflow Definition";
                }
                action(WorkflowStepInstances)
                {
                    Caption = 'Workflow Step Instances';
                    Image = List;
                    RunObject = page "Workflow Step Instances";
                }
                action(WorkflowStepInstancesArchives)
                {
                    Caption = 'Workflow Step Instances Archives';
                    Image = List;
                    RunObject = page "WF Step Instance Archive WFE";
                }
                action(WorkflowWebhookEntries)
                {
                    Caption = 'Workflow Webhook Entries';
                    Image = List;
                    RunObject = page "Workflow Webhook Entries";
                }
                action(ApprovalEntries)
                {
                    Caption = 'Approval Entries';
                    Image = List;
                    RunObject = page "Approval Entries WFE";
                }
                action(WorkflowEventLog)
                {
                    Caption = 'Workflow Event Log';
                    Image = Log;
                    RunObject = page "Workflow Event Log WFE";
                }
                action(RestrictedRecords)
                {
                    Caption = 'Restricted Records';
                    Image = Lock;
                    RunObject = page "Restricted Records";
                }
                group(Purchase)
                {
                    Caption = 'Purchase';

                    action(PostedPurchaseInvoices)
                    {
                        Caption = 'Posted Purchase Invoices';
                        Image = Invoice;
                        RunObject = page "Posted Purchase Invoices";
                    }
                    action(PurchaseOrders)
                    {
                        Caption = 'Purchase Orders';
                        Image = Order;
                        RunObject = page "Purchase Order List";
                    }
                    action(PurchaseInvoices)
                    {
                        Caption = 'Purchase Invoices';
                        Image = Invoice;
                        RunObject = page "Purchase Invoices";
                    }
                    action(PurchaseCreditMemos)
                    {
                        Caption = 'Purchase Credit Memos';
                        Image = CreditMemo;
                        RunObject = page "Purchase Credit Memos";
                    }
                }

                group(Notifications)
                {
                    Caption = 'Notifications';

                    action(NotificationEntries)
                    {
                        Caption = 'Notification Entries';
                        Image = OverdueMail;
                        RunObject = page "Notification Entries";
                    }
                    action(SendNotifications)
                    {
                        ApplicationArea = All;
                        Caption = 'Send Notifications';
                        Image = SendApprovalRequest;
                        RunObject = page "Sent Notification Entries";
                        ToolTip = 'Opens the send notification entries page.';
                    }
                    action(SendEmails)
                    {
                        Caption = 'Send Emails';
                        Image = SendMail;
                        RunObject = page "Sent Emails";
                        ToolTip = 'Opens the sent emails page.';
                    }

                }
                group(Setup)
                {
                    Caption = 'Setup';
                    Image = Setup;

                    action("Workflow Editor Setup")
                    {
                        Caption = 'Workflow Editor Setup';
                        Image = Setup;
                        RunObject = page "Workflow Editor Setup WFE";
                    }
                    action(ApprovalUserSetup)
                    {
                        Caption = 'Approval User Setup';
                        Image = UserSetup;
                        RunObject = page "Approval User Setup";
                    }
                    action(AppResources)
                    {
                        Caption = 'App Resources';
                        Image = ResourceGroup;
                        RunObject = page "App Resource List WFE";
                    }
                }
            }
        }

        area(Promoted)
        {
            actionref(WorkflowStep_Promoted; WorkflowStepEditor) { }
            actionref(ToggleEnabled_Promoted; ToggleEnabled) { }
            actionref(WorkflowEventLog_Promoted; WorkflowEventLog) { }

            group(WorkFlowGroup_Promoted)
            {
                Caption = 'Workflow';
                Image = Workflow;

                actionref(OpenWorkflows_Promoted; OpenWorkflows) { }
                actionref(OpenWorkflowTemplates_Promoted; OpenWorkflowTemplates) { }
                actionref(WorkflowList_Promoted; WorkflowList) { }
                actionref(ApprovalEntries_Promoted; ApprovalEntries) { }
                actionref(RestrictedRecords_Promoted; RestrictedRecords) { }
                actionref(WorkflowTableRelations_Promoted; WorkflowTableRelations) { }
                actionref(WFEventResponseCombi_Promoted; WFEventResponseCombi) { }
                actionref(WFEventResponseCombiList_Promoted; WFEventResponseCombiList) { }
                actionref(WorkflowDefinitionsRef_Promted; WorkflowDefinitions) { }
                actionref(WorkflowWebhookEntries_Promoted; WorkflowWebhookEntries) { }

                group(WorkflowInstances_Promoted)
                {
                    Caption = 'Workflow Instances';
                    Image = Workflow;

                    actionref(WorkflowSteps_Promoted; WorkflowSteps) { }
                    actionref(WorkflowEvents_Promoted; WorkflowEvents) { }
                    actionref(WorkflowResponses_Promoted; WorkflowResponses) { }
                    actionref(WorkflowStepArguments_Promoted; WorkflowStepArguments) { }
                    actionref(WorkflowStepInstances_Promoted; WorkflowStepInstances) { }
                    actionref(WorkflowStepInstancesArchive_Promoted; WorkflowStepInstancesArchives) { }
                }
            }

            group(PurchasePromoted)
            {
                Caption = 'Purchase';
                Image = Purchase;

                actionref(PostedPurchaseInvoicesTPTE_Promoted; PostedPurchaseInvoices) { }
                actionref(PurchaseOrders_Promoted; PurchaseOrders) { }
                actionref(PurchaseInvoicesTPTE_Promoted; PurchaseInvoices) { }
                actionref(PurchaseCreditMemosTPTE_Promoted; PurchaseCreditMemos) { }
            }

            group(NotificationPromoted)
            {
                Caption = 'Notifications';
                Image = SendMail;

                actionref(NotificationEntries_Promoted; NotificationEntries) { }
                actionref(SendNotifications_Promoted; SendNotifications) { }
                actionref(SendEmails_Promoted; SendEmails) { }
            }

            group(SetupPromoted)
            {
                Caption = 'Setup';
                Image = Setup;

                actionref("Workflow Editor Setup_Promoted"; "Workflow Editor Setup") { }
                actionref(ApprovalUserSetup_Promoted; ApprovalUserSetup) { }
                actionref(AppResources_Promoted; AppResources) { }
            }
        }
    }

    views
    {
        view(Workflows)
        {
            Caption = 'Workflows';
            Filters = where(Template = const(false));
            SharedLayout = true;
        }
        view(Templates)
        {
            Caption = 'Templates';
            Filters = where(Template = const(true));
            SharedLayout = true;
        }
        view(Activated)
        {
            Caption = 'Activated';
            Filters = where(Enabled = const(true));
            SharedLayout = true;
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(Template, false);
    end;

    local procedure WorkFlowDelete()
    begin
        if not Confirm('Are you sure you want to delete this workflow?', true) then
            exit;

        if Rec.Template then
            DeleteWorkflowTemplate()
        else
            Rec.Delete(true);
    end;

    local procedure DeleteWorkflowTemplate()
    begin
        Rec.TestField(Enabled, false);
        Rec.Validate(Template, false);
        Rec.Modify(true);
        Rec.Delete(true)
    end;
}