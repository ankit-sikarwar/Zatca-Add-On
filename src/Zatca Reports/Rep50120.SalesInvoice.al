report 50120 "Sales Invoice"
{
    ApplicationArea = All;
    Caption = 'Sales Invoice';
    UsageCategory = Administration;
    DefaultLayout = RDLC;

    RDLCLayout = './Zatca Reports/Layouts/SalesInvoice.rdl';

    Permissions = tabledata "Sales Invoice Header" = RIMD;
    dataset
    {
        dataitem(SalesInvoiceHeader; "Sales Invoice Header")
        {
            // Company Information Fields
            column(Company_Logo; CompInfo.Picture) { }
            column(Company_Footer; CompInfo.Company_Footer) { }
            column(Comp_Name; UpperCase(CompInfo.Name)) { }
            column(Comp_NameArabic; (CompInfo."Name Arabic")) { }
            column(Comp_CityArabic; (CompInfo."City Arabic")) { }
            column(Comp_DistrictArabic; (CompInfo."District Arabic")) { }
            column(Comp_StreetNameArabic; (CompInfo."Street Name Arabic")) { }

            column(Comp_Address; UpperCase(CompInfo.Address)) { }
            column(Comp_Address_2; UpperCase(CompInfo."Address 2")) { }
            column(Comp_City; UpperCase(CompInfo.City)) { }
            column(Comp_Postcode; UpperCase(CompInfo."Post Code")) { }
            column(Comp_RegionCode; UpperCase(CompInfo."Country/Region Code")) { }
            column(Comp_Vat_Reg; CompInfo."VAT Registration No.") { }
            column(Comp_Reg_No; CompInfo."Registration No.") { }

            column(Bank_Name; UpperCase(CompInfo."Bank Name")) { }
            column(Bank_Branch_Name; UpperCase(CompInfo."Bank Branch No.")) { }
            column(Account_Name; UpperCase(CompInfo."Bank Account No.")) { }
            column(Giro_No; UpperCase(CompInfo."Giro No.")) { }
            column(SWIFT_Code; UpperCase(CompInfo."SWIFT Code")) { }
            column(IBAN_No; UpperCase(CompInfo.IBAN)) { }

            // Sales Inv Header Fields

            column(No_SalesInvoiceHeader; "No.") { }
            column(PostingDate_SalesInvoiceHeader; "Posting Date") { }
            column(ZATCAInvoiceNo_SalesInvoiceHeader; "ZATCA Invoice No.") { }
            column(PaymentMethodCode_SalesInvoiceHeader; "Payment Method Code") { }
            column(SelltoCustomerName_SalesInvoiceHeader; "Sell-to Customer Name") { }
            column(VATRegistrationNo_SalesInvoiceHeader; "VAT Registration No.") { }
            column(RegistrationNumber_SalesInvoiceHeader; "Registration Number") { }
            column(SelltoAddress_SalesInvoiceHeader; "Sell-to Address") { }
            column(SelltoAddress2_SalesInvoiceHeader; "Sell-to Address 2") { }
            column(SelltoPostCode_SalesInvoiceHeader; "Sell-to Post Code") { }
            column(SelltoCity_SalesInvoiceHeader; "Sell-to City") { }
            column(SelltoCountryRegionCode_SalesInvoiceHeader; "Sell-to Country/Region Code") { }
            column(NameArabic_SalesInvoiceHeader; "Name Arabic") { }
            column(DistrictArabic_SalesInvoiceHeader; "District Arabic") { }
            column(AddressArabic_SalesInvoiceHeader; "Address Arabic") { }
            column(CityArabic_SalesInvoiceHeader; "City Arabic") { }
            column(External_Document_No_; "External Document No.") { }
            column(ZatcaQR; ZatcaQR) { }
            column(CurrFactor; CurrFactor) { }
            column(LessAdvanceTotal; LessAdvanceTotal) { }


            dataitem("Sales Comment Line"; "Sales Comment Line")
            {
                DataItemLinkReference = SalesInvoiceHeader;
                DataItemLink = "No." = field("No.");

                column(Comment_PostSalesInv; Comment) { }
            }

            dataitem("Sales Invoice Line"; "Sales Invoice Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemLinkReference = SalesInvoiceHeader;


                // Sales Inv Line Fields

                column(No_SalesInvoiceLine; "No.") { }

                column(Description_SalesInvLine; Description) { }

                column(Quantity_SalesInvoiceLine; Quantity) { }

                column(UOM_SalesInvLine; "Unit of Measure Code") { }
                column(UnitPrice_SalesInvoiceLine; "Unit Price") { }
                column(Amount_SalesInvoiceLine; Amount) { }
                column(LineAmount_SalesInvoiceLine; "Line Amount") { }
                column(VATIdentifier_SalesInvoiceLine; "VAT Identifier") { }
                column(AmountIncludingVAT_SalesInvoiceLine; "Amount Including VAT") { }
                column(VatAmountPerLine; VatAmountPerLine) { }
                column(AmtAfterDiscount; AmtAfterDiscount) { }
                column(SerialNo; SerialNo) { }
                column(SubTotalG; SubTotalG) { }

                column(TotalLessDiscountG; TotalLessDiscountG) { }

                column(TotalSR; TotalSR) { }

                column(TotalVATG; TotalVATG) { }

                column(GrandTotalG; GrandTotalG) { }
                column(NetTotalInclVAT; NetTotalInclVAT) { }

                // Calculated Fields
                trigger OnAfterGetRecord()
                begin

                    VatAmountPerLine := "Sales Invoice Line"."Amount Including VAT" - "Sales Invoice Line".Amount;
                    AmtAfterDiscount := Amount / Quantity;

                    SubTotalG += (Quantity * "Unit Price");
                    TotalLessDiscountG += ("Line Discount Amount" + "Inv. Discount Amount");

                    TotalVATG := TotalVATG + "Sales Invoice Line"."Amount Including VAT" - "Sales Invoice Line".Amount;
                    TotalSR := SubTotalG - TotalLessDiscountG;
                    GrandTotalG := TotalSR + TotalVATG;
                    NetTotalInclVAT := GrandTotalG - LessAdvanceTotal;

                    If Type <> Type::" " then
                        SerialNo := SerialNo + 1;
                end;

                trigger OnPreDataItem()
                begin
                    "Sales Invoice Line".SetFilter(Quantity, '>=%1', 0);
                    "Sales Invoice Line".SetFilter(Type, '<>%1', "Sales Invoice Line".Type::" ");
                    CalculateLessAdvance();
                end;
            }
            trigger OnAfterGetRecord()
            begin
                Base64ToTempBlob(GetBase64TextFromBlob(SalesInvoiceHeader), QRCode);

                If SalesInvoiceHeader."Currency Code" <> '' then
                    CurrFactor := SalesInvoiceHeader."Currency Factor"
                else
                    CurrFactor := 1;
            end;
        }
    }

    trigger OnInitReport()
    begin
        CompInfo.get();
        CompInfo.CalcFields(Picture);
        CompInfo.CalcFields(Company_Footer);
    end;

    procedure Base64ToTempBlob(Base64Text: Text; var TempBlob: Codeunit "Temp Blob")
    var
        Base64Convert: Codeunit "Base64 Convert";
        OutStream: OutStream;
        Instr: InStream;
        FileName: Text;
    begin
        If SalesInvoiceHeader."QR CODE".HasValue then begin
            TempBlob.CreateOutStream(OutStream);
            Base64Convert.FromBase64(Base64Text, OutStream);
            TempBlob.CreateInStream(Instr);
            FileName := 'ZatcaQR_' + SalesInvoiceHeader."No." + '.png';
            Clear(SalesInvoiceHeader.ZatcaQR);
            SalesInvoiceHeader.ZatcaQR.ImportStream(Instr, FileName);
            SalesInvoiceHeader.Modify();
        end;
    end;


    procedure GetBase64TextFromBlob(var SalesInvHdr: Record "Sales Invoice Header"): Text
    var
        InStr: InStream;
        Base64ImageText: Text;
    begin
        SalesInvHdr.CalcFields("QR CODE");

        if SalesInvHdr."QR CODE".HasValue then begin
            SalesInvHdr."QR CODE".CreateInStream(InStr);
            InStr.ReadText(Base64ImageText);
        end;

        exit(Base64ImageText);
    end;

    local procedure CalculateLessAdvance()
    var
        SalesLineL: Record "Sales Invoice Line";
    begin
        SalesLineL.Reset();
        SalesLineL.SetRange("Document No.", SalesInvoiceHeader."No.");
        SalesLineL.SetFilter(Quantity, '<%1', 0);
        If SalesLineL.FindSet() then begin
            repeat
                LessAdvanceTotal := LessAdvanceTotal + SalesLineL."Amount Including VAT";
            until SalesLineL.Next() = 0;
        end;
        LessAdvanceTotal := Abs(LessAdvanceTotal);
    end;

    var
        CompInfo: Record "Company Information";
        VatAmountPerLine: Decimal;
        AmtAfterDiscount: Decimal;
        SerialNo: Integer;
        SubTotalG: Decimal;
        TotalLessDiscountG: Decimal;
        TotalSR: Decimal;
        TotalVATG: Decimal;
        GrandTotalG: Decimal;
        QRCode: Codeunit "Temp Blob";
        GeneralLedSetup: Record "General Ledger Setup";
        CurrExchG: Record "Currency Exchange Rate";
        CurrFactor: Decimal;
        LessAdvanceTotal: Decimal;
        NetTotalInclVAT: Decimal;


    // field(29; Picture; BLOB)
    // {
    //     Caption = 'Picture';
    //     SubType = Bitmap;

    //     trigger OnValidate()
    //     begin
    //         PictureUpdated := true;
    //     end;
    // }
}
