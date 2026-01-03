# 🎮 Escape do Professor - Jogo Roblox

## Descrição
Um jogo de terror/educativo onde o jogador precisa responder perguntas matemáticas para escapar de um professor louco!

## Estrutura do Projeto

```
roblox_game/
├── README.md                    # Este arquivo
├── INSTRUCOES_INSTALACAO.md     # Como instalar no Roblox Studio
├── ServerScriptService/         # Scripts do servidor
│   ├── GameManager.lua          # Gerenciador principal do jogo
│   ├── ProfessorAI.lua          # IA do Professor (Pathfinding)
│   ├── PunishmentSystem.lua     # Sistema de castigo
│   └── ProductHandler.lua       # Handler do Developer Product
├── ReplicatedStorage/           # Módulos compartilhados
│   ├── MathQuestions.lua        # Módulo de perguntas matemáticas
│   ├── GameConfig.lua           # Configurações do jogo
│   └── RemoteEvents/            # Comunicação cliente-servidor
├── StarterGui/                  # Interface do usuário
│   └── GameUI.lua               # LocalScript da interface
└── StarterPlayerScripts/        # Scripts do jogador
    └── PlayerController.lua     # Controle do jogador
```

## Características
- ✅ 3 níveis de dificuldade (Fácil, Médio, Difícil)
- ✅ Sistema de perguntas matemáticas
- ✅ IA do Professor com Pathfinding
- ✅ Sala do Castigo com timer de 3 minutos
- ✅ Developer Product para sair do castigo (5 Robux)
- ✅ Comunicação Cliente-Servidor via RemoteEvents

## Como Usar
Siga as instruções no arquivo `INSTRUCOES_INSTALACAO.md`
