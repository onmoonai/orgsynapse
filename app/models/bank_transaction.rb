# A movement on a bank account. Counterparty is resolved heuristically from
# the transaction description — this is where entity resolution shines.
class BankTransaction < EconomicEvent
  belongs_to :account, optional: true
end
