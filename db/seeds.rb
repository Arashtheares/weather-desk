accounts = { "member" => ["DEMO_MEMBER_EMAIL", "DEMO_MEMBER_PASSWORD"],
  "admin" => ["DEMO_ADMIN_EMAIL", "DEMO_ADMIN_PASSWORD"] }

accounts.each do |role, (email_key, password_key)|
  email = ENV[email_key]
  password = ENV[password_key]
  next if Rails.env.production? && email.blank? && password.blank?
  email ||= "#{role}@example.test"
  password ||= "Local-only-#{role}-2026" unless Rails.env.production?
  abort "Provide an email and a password of at least 16 bytes for #{role}" if email.blank? || password.to_s.bytesize < 16

  user = User.find_or_initialize_by(email: email)
  if user.new_record?
    User.transaction do
      user.update!(password: password, role: role)
      user.locations.create!(name: "Brisbane", query: "brisbane")
    end
  elsif user.role != role
    abort "Account already exists with a different role"
  end
end
