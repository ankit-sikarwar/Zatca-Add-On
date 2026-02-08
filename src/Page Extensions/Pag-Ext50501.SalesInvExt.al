pageextension 50501 SalesInvExt extends "Posted Sales Invoice"
{
    actions
    {
        addlast("&Invoice")
        {
            action(PrintCustom)
            {
                ApplicationArea = All;
                Caption = 'Invoice';

                trigger OnAction()
                var
                    SalesOrderRec: Record "Sales Invoice Header";
                    SOReport: Report "Sales Invoice";
                begin
                    SalesOrderRec.Reset();
                    SalesOrderRec.SetRange("No.", Rec."No.");
                    Report.RunModal(50120, true, true, SalesOrderRec);
                end;
            }
        }
    }
}