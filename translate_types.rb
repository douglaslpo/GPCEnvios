
types_map = {
  'Task' => 'Tarefa',
  'Milestone' => 'Marco',
  'Phase' => 'Fase',
  'Feature' => 'Funcionalidade',
  'Epic' => 'Épico',
  'User Story' => 'História de Usuário',
  'Bug' => 'Erro'
}

Type.all.each do |t|
  if types_map[t.name]
    t.name = types_map[t.name]
    t.save
    puts "Renamed #{types_map.key(t.name)} to #{t.name}"
  end
end
puts "Types translation update complete."
