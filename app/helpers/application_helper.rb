module ApplicationHelper
  def nav_class(path)
    current_page?(path) ? "active" : nil
  end

  def short_date(date)
    date.strftime("%b %-d, %Y")
  rescue StandardError
    date.to_s
  end

  def currency_symbol(code)
    { "USD" => "$", "GBP" => "£", "TRY" => "₺", "EUR" => "€" }.fetch(code, "#{code} ")
  end
end
