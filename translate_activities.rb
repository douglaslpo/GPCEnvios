
activity_map = {
  'Management' => 'Gestão Administrativa',
  'Specification' => 'Especificação de Requisitos',
  'Development' => 'Desenvolvimento de Software',
  'Testing' => 'Testes & Qualidade',
  'Support' => 'Suporte Técnico',
  'Other' => 'Outras Atividades'
}

TimeEntryActivity.all.each do |a|
  if activity_map[a.name]
    new_name = activity_map[a.name]
    a.name = new_name
    if a.save
      puts "Renamed '#{activity_map.key(new_name)}' to '#{new_name}'"
    else
      puts "Failed to rename #{a.name}: #{a.errors.full_messages}"
    end
  end
end

# Check if 'Reuniões' exists, if not create
unless TimeEntryActivity.exists?(name: 'Reuniões')
  a = TimeEntryActivity.new(name: 'Reuniões', active: true)
  if a.save
    puts "Created 'Reuniões'"
  else
    puts "Failed to create 'Reuniões': #{a.errors.full_messages}"
  end
end

# Check if 'Pesquisa & Inovação' exists
unless TimeEntryActivity.exists?(name: 'Pesquisa & Inovação')
  a = TimeEntryActivity.new(name: 'Pesquisa & Inovação', active: true)
  if a.save
    puts "Created 'Pesquisa & Inovação'"
  end
end

# Check if 'Implantação (Deploy)' exists
unless TimeEntryActivity.exists?(name: 'Implantação (Deploy)')
  a = TimeEntryActivity.new(name: 'Implantação (Deploy)', active: true)
  if a.save
    puts "Created 'Implantação (Deploy)'"
  end
end
