class Organization < Party
  validates :tax_id, uniqueness: { scope: :tenant_id }, allow_blank: true
end
