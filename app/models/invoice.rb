class Invoice < ApplicationRecord
  belongs_to :appointment
  enum :status,  { draft: 0, sent: 1, paid: 2 }
end
