# frozen_string_literal: true

namespace :ai_core do
  desc 'Habilita módulo AI Core em todos os projetos e permissão para todos os roles'
  task setup_all: :environment do
    puts "🚀 Configurando AI Core para todos os projetos e usuários..."
    
    # 1. Habilitar módulo ai_core em todos os projetos ativos
    projects = Project.where(active: true)
    enabled_count = 0
    
    projects.find_each do |project|
      unless project.module_enabled?(:ai_core)
        EnabledModule.create!(project: project, name: 'ai_core')
        enabled_count += 1
        puts "  ✅ Módulo habilitado no projeto: #{project.name} (#{project.id})"
      else
        puts "  ⏭️  Módulo já habilitado no projeto: #{project.name} (#{project.id})"
      end
    end
    
    puts "\n📊 Projetos atualizados: #{enabled_count} de #{projects.count}"
    
    # 2. Adicionar permissão view_ai_suggestions a todos os roles
    roles = Role.where(builtin: 0) # Apenas roles customizados (não builtin)
    permission_name = 'view_ai_suggestions'
    permission_count = 0
    
    roles.find_each do |role|
      unless role.permissions.include?(permission_name)
        RolePermission.create!(role: role, permission: permission_name)
        permission_count += 1
        puts "  ✅ Permissão adicionada ao role: #{role.name} (#{role.id})"
      else
        puts "  ⏭️  Permissão já existe no role: #{role.name} (#{role.id})"
      end
    end
    
    puts "\n📊 Roles atualizados: #{permission_count} de #{roles.count}"
    
    # 3. Adicionar permissão aos roles builtin também (Member, Non-member, Anonymous)
    builtin_roles = Role.where.not(builtin: 0)
    builtin_count = 0
    
    builtin_roles.find_each do |role|
      unless role.permissions.include?(permission_name)
        RolePermission.create!(role: role, permission: permission_name)
        builtin_count += 1
        puts "  ✅ Permissão adicionada ao role builtin: #{role.name} (builtin: #{role.builtin})"
      else
        puts "  ⏭️  Permissão já existe no role builtin: #{role.name} (builtin: #{role.builtin})"
      end
    end
    
    puts "\n📊 Roles builtin atualizados: #{builtin_count} de #{builtin_roles.count}"
    
    # Resumo final
    total_projects = Project.where(active: true).count
    projects_with_module = EnabledModule.where(name: 'ai_core').count
    total_roles = Role.count
    roles_with_permission = Role.joins(:role_permissions)
                                 .where(role_permissions: { permission: permission_name })
                                 .distinct
                                 .count
    
    puts "\n" + "="*60
    puts "✅ CONFIGURAÇÃO CONCLUÍDA!"
    puts "="*60
    puts "Projetos com módulo AI Core: #{projects_with_module} de #{total_projects}"
    puts "Roles com permissão view_ai_suggestions: #{roles_with_permission} de #{total_roles}"
    puts "="*60
  end
  
  desc 'Remove módulo AI Core de todos os projetos e permissão de todos os roles'
  task remove_all: :environment do
    puts "⚠️  Removendo AI Core de todos os projetos e roles..."
    
    # Remover módulo de todos os projetos
    deleted_modules = EnabledModule.where(name: 'ai_core').delete_all
    puts "  🗑️  Removidos #{deleted_modules} módulos de projetos"
    
    # Remover permissão de todos os roles
    deleted_permissions = RolePermission.where(permission: 'view_ai_suggestions').delete_all
    puts "  🗑️  Removidas #{deleted_permissions} permissões de roles"
    
    puts "\n✅ Remoção concluída!"
  end
  
  desc 'Mostra status atual do AI Core'
  task status: :environment do
    puts "📊 Status do AI Core"
    puts "="*60
    
    total_projects = Project.where(active: true).count
    projects_with_module = EnabledModule.where(name: 'ai_core').count
    
    puts "Projetos ativos: #{total_projects}"
    puts "Projetos com módulo AI Core: #{projects_with_module}"
    puts "Projetos sem módulo: #{total_projects - projects_with_module}"
    
    puts "\n" + "-"*60
    
    total_roles = Role.count
    roles_with_permission = Role.joins(:role_permissions)
                                 .where(role_permissions: { permission: 'view_ai_suggestions' })
                                 .distinct
                                 .count
    
    puts "Total de roles: #{total_roles}"
    puts "Roles com permissão view_ai_suggestions: #{roles_with_permission}"
    puts "Roles sem permissão: #{total_roles - roles_with_permission}"
    
    puts "\n" + "-"*60
    
    if projects_with_module == total_projects && roles_with_permission == total_roles
      puts "✅ Tudo configurado corretamente!"
    else
      puts "⚠️  Execute: rake ai_core:setup_all"
    end
  end
end

