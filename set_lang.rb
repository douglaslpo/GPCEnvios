begin
  u = User.find(4)
  u.language = 'pt-BR'
  if u.save
    puts "User #{u.login} language set to #{u.language}"
  else
    puts "Failed to save user: #{u.errors.full_messages}"
  end
rescue ActiveRecord::RecordNotFound
  puts "User 4 not found. Trying admin..."
  u = User.where(admin: true).first
  if u
    u.language = 'pt-BR'
    u.save
    puts "Admin user #{u.login} language set to #{u.language}"
  end
end
