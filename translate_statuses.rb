
status_map = {
  'New' => 'Novo',
  'In specification' => 'Em Especificação',
  'Specified' => 'Especificado',
  'Confirmed' => 'Confirmado',
  'To be scheduled' => 'Para Agendar',
  'Scheduled' => 'Agendado',
  'In progress' => 'Em Progresso',
  'Developed' => 'Desenvolvido',
  'In testing' => 'Em Teste',
  'Tested' => 'Testado',
  'Test failed' => 'Falta no Teste',
  'Closed' => 'Fechado',
  'On hold' => 'Em Espera',
  'Rejected' => 'Rejeitado'
}

Status.all.each do |s|
  if status_map[s.name]
    new_name = status_map[s.name]
    puts "Renaming '#{s.name}' to '#{new_name}'"
    s.name = new_name
    if s.save
      puts "Success."
    else
      puts "Failed: #{s.errors.full_messages}"
    end
  end
end
puts "Status translation update complete."
