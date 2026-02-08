report 50121 "Credit Memo Report"
{
    ApplicationArea = All;
    Caption = 'Credit Memo Report';
    UsageCategory = Administration;
    DefaultLayout = RDLC;
    RDLCLayout = './Zatca Reports/Layouts/CreditMemo.rdl';
    Permissions = tabledata "Sales Cr.Memo Header" = rm;

    dataset
    {
        dataitem("Sales_Cr_Memo_Header"; "Sales Cr.Memo Header")
        {
            column(CurrFactor; CurrFactor) { }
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

            column(No_SalesCrMemoHeader; "No.") { }
            column(PostingDate_SalesCrMemoHeader; "Posting Date") { }
            column(PaymentMethodCode_SalesCrMemoHeader; "Payment Method Code") { }
            column(SelltoCustomerName_SalesCrMemoHeader; "Sell-to Customer Name") { }
            column(VATRegistrationNo_SalesCrMemoHeader; "VAT Registration No.") { }
            column(RegistrationNumber_SalesCrMemoHeader; "Registration Number") { }
            column(SelltoAddress_SalesCrMemoHeader; "Sell-to Address") { }
            column(SelltoAddress2_SalesCrMemoHeader; "Sell-to Address 2") { }
            column(SelltoPostCode_SalesCrMemoHeader; "Sell-to Post Code") { }
            column(SelltoCity_SalesCrMemoHeader; "Sell-to City") { }
            column(SelltoCountryRegionCode_SalesCrMemoHeader; "Sell-to Country/Region Code") { }
            column(ExternalDocumentNo_SalesCrMemoHeader; "External Document No.") { }


            column(NameArabic_SalesCrMemoHeader; "Name Arabic") { }
            column(DistrictArabic_SalesCrMemoHeader; "District Arabic") { }
            column(AddressArabic_SalesCrMemoHeader; "Address Arabic") { }
            column(CityArabic_SalesCrMemoHeader; "City Arabic") { }
            column(ZatcaQR; ZatcaQR) { }
            column(ZATCA_Invoice_No_; "ZATCA Invoice No.") { }

            dataitem("Sales Comment Line"; "Sales Comment Line")
            {
                DataItemLinkReference = Sales_Cr_Memo_Header;
                DataItemLink = "No." = field("No.");

                column(Comment_PostSalesCrMemo; Comment) { }
            }

            dataitem("Sales Cr.Memo Line"; "Sales Cr.Memo Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemLinkReference = Sales_Cr_Memo_Header;

                column(no_SalesCrMemoLine; "No.") { }
                column(Description__SalesCrMemoLine; Description) { }
                column(Quantity_SalesCrMemoLine; Quantity) { }
                column(UOM_SalesCrMemoLine; "Unit of Measure Code") { }
                column(Unit_Price_SalesCrMemoLine; "Unit Price") { }
                column(Amount__SalesCrMemoLine; Amount) { }
                column(LineAmount_SalesCrMemoLine; "Line Amount") { }
                column(VATIdentifier_SalesCrMemoLine; "VAT Identifier") { }
                column(AmountIncludingVAT_SalesCrMemoLine; "Amount Including VAT") { }

                column(VatAmountPerLine; VatAmountPerLine) { }
                column(AmtAfterDiscount; AmtAfterDiscount) { }
                column(SerialNo; SerialNo) { }
                column(SubTotalG; SubTotalG) { }

                column(TotalLessDiscountG; TotalLessDiscountG) { }

                column(TotalSR; TotalSR) { }

                column(TotalVATG; TotalVATG) { }

                column(GrandTotalG; GrandTotalG) { }

                trigger OnAfterGetRecord()
                begin

                    VatAmountPerLine := "Sales Cr.Memo Line"."Amount Including VAT" - "Sales Cr.Memo Line".Amount;
                    AmtAfterDiscount := Amount / Quantity;

                    SubTotalG += (Quantity * "Unit Price");
                    TotalLessDiscountG += ("Line Discount Amount" + "Inv. Discount Amount");
                    TotalSR := SubTotalG - TotalLessDiscountG;
                    TotalVATG := TotalVATG + "Sales Cr.Memo Line"."Amount Including VAT" - "Sales Cr.Memo Line".Amount;

                    GrandTotalG := TotalSR + TotalVATG;

                    If Type <> Type::" " then
                        SerialNo := SerialNo + 1;
                end;

                trigger OnPreDataItem()
                begin
                    "Sales Cr.Memo Line".SetFilter(Type, '<>%1', "Sales Cr.Memo Line".Type::" ");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Base64ToTempBlob(GetBase64TextFromBlob(Sales_Cr_Memo_Header), QRCode);

                If Sales_Cr_Memo_Header."Currency Code" <> '' then
                    CurrFactor := Sales_Cr_Memo_Header."Currency Factor"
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
        If Sales_Cr_Memo_Header."QR CODE".HasValue then begin
            TempBlob.CreateOutStream(OutStream);
            Base64Convert.FromBase64(Base64Text, OutStream);
            TempBlob.CreateInStream(Instr);
            FileName := 'ZatcaQR_' + Sales_Cr_Memo_Header."No." + '.png';
            Clear(Sales_Cr_Memo_Header.ZatcaQR);
            Sales_Cr_Memo_Header.ZatcaQR.ImportStream(Instr, FileName);
            Sales_Cr_Memo_Header.Modify();
        end;
    end;


    procedure GetBase64TextFromBlob(var SalesCrMemo: Record "Sales Cr.Memo Header"): Text
    var
        InStr: InStream;
        Base64ImageText: Text;
    begin
        SalesCrMemo.CalcFields("QR CODE");

        if SalesCrMemo."QR CODE".HasValue then begin
            SalesCrMemo."QR CODE".CreateInStream(InStr);
            InStr.ReadText(Base64ImageText);
        end;

        exit(Base64ImageText);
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
        CurrFactor: Decimal;
        QRCode: Codeunit "Temp Blob";
}
