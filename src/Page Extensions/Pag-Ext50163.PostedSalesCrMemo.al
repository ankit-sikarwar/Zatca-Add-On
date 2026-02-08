pageextension 50163 PostedSalesCrMemo extends "Posted Sales Credit Memo"
{
    actions
    {
        addlast("&Cr. Memo")
        {
            action(PrintCustom)
            {
                ApplicationArea = All;
                Caption = 'Credit Memo Report';

                trigger OnAction()
                var
                    PostedSalesCrMemoRec: Record "Sales Cr.Memo Header";
                    SOReport: Report "Sales Invoice";
                begin
                    PostedSalesCrMemoRec.Reset();
                    PostedSalesCrMemoRec.SetRange("No.", Rec."No.");
                    Report.RunModal(50121, true, true, PostedSalesCrMemoRec);
                end;
            }
        }
    }
}
