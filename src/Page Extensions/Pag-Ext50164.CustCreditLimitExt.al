pageextension 50164 "Cust Credit Limit Ext" extends "Customer Card"
{
    // layout
    // {
    //     modify("Credit Limit (LCY)")
    //     {
    //         trigger OnAfterValidate()
    //         var
    //             WorkflowManagement: Codeunit "Workflow Management";
    //             ApprovalEntry: Record "Approval Entry";
    //             IsWorkflowEnabled: Boolean;
    //             HasPendingApproval: Boolean;
    //         begin
    //             Clear(isBalanceExhausted);
    //             if (xRec."Credit Limit (LCY)" <> Rec."Credit Limit (LCY)") or (xRec."Balance (LCY)" <> Rec."Balance (LCY)") then begin
    //                 If (Rec."Credit Limit (LCY)" > 0) then begin
    //                     isBalanceExhausted := Rec."Balance (LCY)" >= xRec."Credit Limit (LCY)";

    //                     If isBalanceExhausted then begin
    //                         Rec.Validate(Blocked, Rec.Blocked::Ship);
    //                     end else
    //                         Rec.Validate(Blocked, Rec.Blocked::" ");

    //                     Rec.Modify();
    //                     CurrPage.Update();
    //                 end;
    //             end
    //         end;
    //     }

    //     modify(Blocked)
    //     {
    //         Editable = false;
    //     }
    // }

    // local procedure UpdateBlocking()
    // var
    //     ShouldBlock: Boolean;
    // begin
    //     ShouldBlock := false;

    //     if Rec."Credit Limit (LCY)" > 0 then
    //         ShouldBlock := Rec."Balance (LCY)" >= Rec."Credit Limit (LCY)";

    //     if ShouldBlock then
    //         Rec.Blocked := Rec.Blocked::Ship
    //     else
    //         Rec.Blocked := Rec.Blocked::" ";

    //     Rec.Modify();
    //     CurrPage.Update(false);
    // end;

    // trigger OnAfterGetRecord()
    // var
    //     WorkflowManagement: Codeunit "Workflow Management";
    //     ApprovalEntry: Record "Approval Entry";
    //     IsWorkflowEnabled: Boolean;
    //     HasPendingApproval: Boolean;
    // begin
    //     ApprovalEntry.SetRange("Table ID", Database::Customer);
    //     ApprovalEntry.SetRange("Record ID to Approve", Rec.RecordId);
    //     ApprovalEntry.SetRange(Status, ApprovalEntry.Status::Open);
    //     If ApprovalEntry.FindFirst() then
    //         HasPendingApproval := not ApprovalEntry.IsEmpty();

    //     If not (HasPendingApproval) then begin
    //         If (Rec."Credit Amount (LCY)" <> 0) or (Rec."Balance (LCY)" <> 0) then begin
    //             if (Rec."Credit Limit (LCY)" <> LastCreditLimit) or
    //                       (Rec."Balance (LCY)" <> LastBalanceLCY) then begin

    //                 UpdateBlocking();

    //                 LastCreditLimit := Rec."Credit Limit (LCY)";
    //                 LastBalanceLCY := Rec."Balance (LCY)";
    //             end;
    //         end;
    //     end;
    // end;

    // var
    //     IsEditable: Boolean;
    //     CustomerAddress: Text;
    //     isBalanceExhausted: Boolean;
    //     LastCreditLimit: Decimal;
    //     LastBalanceLCY: Decimal;
}
