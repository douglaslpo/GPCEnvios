
cf_map = {
  'CF DEV string' => 'Código de Referência',
  'CF DEV text' => 'Especificação Técnica',
  'CF DEV date' => 'Data de Entrega Prevista',
  'CF DEV int' => 'Pontos de Complexidade',
  'CF DEV float' => 'Orçamento Estimado',
  'CF DEV user' => 'Revisor Técnico',
  'CF DEV version' => 'Versão Alvo',
  'CF DEV required text' => 'Critérios de Aceite',
  'CF DEV intrange' => 'Faixa de Esforço (Horas)',
  'CF DEV list' => 'Prioridade de Negócio',
  'CF DEV multilist' => 'Plataformas Afetadas'
}

CustomField.all.each do |cf|
  if cf_map[cf.name]
    new_name = cf_map[cf.name]
    puts "Renaming '#{cf.name}' to '#{new_name}'"
    cf.name = new_name
    
    # Atualizar opções se for lista (opcional, só exemplo)
    if cf.field_format == 'list' || cf.field_format == 'list'
       # Poderíamos traduzir opções aqui se necessário
    end
    
    if cf.save
      puts "Success."
    else
      puts "Failed: #{cf.errors.full_messages}"
    end
  end
end
puts "Custom Fields translation update complete."
