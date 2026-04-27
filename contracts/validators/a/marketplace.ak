use cardano/transaction.{InlineDatum,OutputReference, Transaction}
use cardano/address.{VerificationKey}
use cardano/assets
use contracts/types.{MarketDatum, MarketAction, MBuy, MEdit, MDelist}
use aiken/collection/list


validator market{
    spend(
        datum: Option<MarketDatum>,
        r: MarketAction,
        oref: OutputReference,
        tx: Transaction
    ) -> Bool{
        expect Some(d) = datum

        //Sell assets for a fixed price ADA
        //Seller can remove assets (Delist)
        //Seller can update listing (Edit)
        //Anyone can buy if they pay the seller (Buy)

        when r is {
            MBuy -> {
                expect Some(payment) = 
                list.find(
                    tx.outputs,
                    fn(output) {
                        output.address.payment_credential == VerificationKey(d.seller)
                    }
                )

            assets.lovelace_of(payment.value) == d.price
            }
            MEdit { price } -> {
                expect Some(ownInput) =
                list.find(
                    tx.inputs,
                    fn(input) {
                        input.output_reference == oref
                    }
                )

                let ownHash = ownInput.output.address.payment_credential

                expect Some(ownOutput) = 
                list.find(
                    tx.outputs,
                    fn(output) {
                        output.address.payment_credential == ownHash && output.value == ownInput.output.value
                    }
                )

                expect InlineDatum(datum) = ownOutput.datum
                expect newDatum: MarketDatum = datum
                
                and {
                newDatum.seller == d.seller,
                newDatum.price == price,
                list.has(
                    tx.extra_signatories,
                    d.seller,
                    ),
                }
            }
            MDelist -> {
                list.has(tx.extra_signatories, d.seller)
            }
        }
    }

    else(_){
        fail
    }
}