# 🎮 GUIA COMPLETO - Escape do Professor

## 📋 ÍNDICE
1. [Visão Geral do Jogo](#1-visão-geral-do-jogo)
2. [Estrutura de Arquivos](#2-estrutura-de-arquivos)
3. [Passo a Passo de Instalação](#3-passo-a-passo-de-instalação)
4. [Configuração do Developer Product](#4-configuração-do-developer-product)
5. [Criação do Mapa](#5-criação-do-mapa)
6. [Testando o Jogo](#6-testando-o-jogo)
7. [Solução de Problemas](#7-solução-de-problemas)

---

## 1. VISÃO GERAL DO JOGO

### 🎯 Mecânicas Principais:
- **Perguntas Matemáticas**: O Professor NPC faz perguntas ao jogador
- **Perseguição**: Se errar, o Professor persegue o jogador usando Pathfinding
- **Castigo**: Se for pego, vai para a Sala do Castigo por 3 minutos
- **Escape Pago**: Pode pagar 5 Robux para sair imediatamente

### 🎚️ Dificuldades:
| Dificuldade | Operações | Velocidade do Professor |
|-------------|-----------|------------------------|
| 🟢 Fácil | Soma e Subtração | Lento (8) |
| 🟡 Médio | Multiplicação | Médio (14) |
| 🔴 Difícil | Divisão e Mistas | Rápido (20) |

---

## 2. ESTRUTURA DE ARQUIVOS

```
📁 Escape do Professor
│
├── 📂 ServerScriptService (Scripts do Servidor)
│   ├── 📄 SetupRemotes.lua      ← DEVE SER O PRIMEIRO!
│   ├── 📄 GameManager.lua       ← Gerenciador principal
│   ├── 📄 ProfessorAI.lua       ← IA do Professor
│   ├── 📄 PunishmentSystem.lua  ← Sistema de castigo
│   └── 📄 ProductHandler.lua    ← Compras de Robux
│
├── 📂 ReplicatedStorage (Compartilhado)
│   ├── 📂 Modules
│   │   ├── 📄 GameConfig.lua    ← Configurações
│   │   └── 📄 MathQuestions.lua ← Gerador de perguntas
│   └── 📂 RemoteEvents          ← Criado automaticamente
│
├── 📂 StarterGui (Interface)
│   └── 📂 GameUI (ScreenGui)
│       └── 📄 GameUIScript.lua  ← Interface completa
│
├── 📂 StarterPlayerScripts (Scripts do Jogador)
│   └── 📄 PlayerController.lua  ← Efeitos visuais
│
└── 📂 Workspace (Mapa)
    ├── 🧍 Professor             ← NPC do Professor
    ├── 📍 SpawnLocation         ← Spawn principal
    ├── 📍 PunishmentSpawn       ← Spawn do castigo
    └── 🏫 (Estrutura da escola) ← Seu mapa
```

---

## 3. PASSO A PASSO DE INSTALAÇÃO

### ETAPA 1: Criar Projeto no Roblox Studio

1. Abra o **Roblox Studio**
2. Clique em **"New"** → **"Baseplate"**
3. Salve: **File** → **Save to Roblox As...**
4. Dê o nome: **"Escape do Professor"**

### ETAPA 2: Criar as Pastas

**No Explorer, crie esta estrutura:**

```
📂 ReplicatedStorage
   └── 📁 Modules (Folder)
```

**Para criar:**
1. Clique direito em **ReplicatedStorage**
2. **Insert Object** → **Folder**
3. Renomeie para **"Modules"**

### ETAPA 3: Adicionar os ModuleScripts

**Em ReplicatedStorage → Modules:**

1. Clique direito na pasta **Modules**
2. **Insert Object** → **ModuleScript**
3. Renomeie para **"GameConfig"**
4. Cole o código de `GameConfig.lua`
5. Repita para **"MathQuestions"**

### ETAPA 4: Adicionar os Scripts do Servidor

**Em ServerScriptService:**

1. Clique direito em **ServerScriptService**
2. **Insert Object** → **Script**
3. Renomeie para **"SetupRemotes"** ⚠️ (DEVE SER O PRIMEIRO!)
4. Cole o código de `SetupRemotes.lua`

**Repita para os outros scripts (na ordem):**
- **SetupRemotes** ← Primeiro!
- **GameManager**
- **ProfessorAI**
- **PunishmentSystem**
- **ProductHandler**

### ETAPA 5: Adicionar a Interface

**Em StarterGui:**

1. Clique direito em **StarterGui**
2. **Insert Object** → **ScreenGui**
3. Renomeie para **"GameUI"**
4. Clique direito no **GameUI**
5. **Insert Object** → **LocalScript**
6. Renomeie para **"GameUIScript"**
7. Cole o código de `GameUI.lua`

### ETAPA 6: Adicionar o PlayerController

**Em StarterPlayer → StarterPlayerScripts:**

1. No Explorer, encontre **StarterPlayer**
2. Expanda e encontre **StarterPlayerScripts**
3. Clique direito → **Insert Object** → **LocalScript**
4. Renomeie para **"PlayerController"**
5. Cole o código de `PlayerController.lua`

---

## 4. CONFIGURAÇÃO DO DEVELOPER PRODUCT

### Passo 1: Publicar o Jogo

1. No Roblox Studio: **File** → **Publish to Roblox**
2. Configure as informações do jogo
3. Clique em **Create**

### Passo 2: Criar o Developer Product

1. Acesse: https://create.roblox.com
2. Selecione seu jogo **"Escape do Professor"**
3. Vá em **"Monetization"** → **"Developer Products"**
4. Clique em **"Create a Developer Product"**
5. Configure:
   - **Name:** Sair do Castigo
   - **Price:** 5 (Robux)
   - **Description:** Saia imediatamente da Sala do Castigo!
6. Clique em **"Create Developer Product"**
7. **COPIE O ID DO PRODUTO** (número na URL ou na lista)

### Passo 3: Atualizar o Código

1. Abra o ModuleScript **GameConfig** em ReplicatedStorage/Modules
2. Encontre a linha:
```lua
GameConfig.ESCAPE_PRODUCT_ID = 0 -- << SUBSTITUA PELO SEU ID!
```
3. Substitua `0` pelo ID que você copiou:
```lua
GameConfig.ESCAPE_PRODUCT_ID = 123456789 -- Seu ID aqui
```

---

## 5. CRIAÇÃO DO MAPA

### 5.1 Criar o Professor NPC

1. Na aba **Home**, clique em **"Rig Builder"**
2. Selecione **"R6"** ou **"R15"**
3. Clique em **"Insert Rig"**
4. O Rig aparecerá no centro do mapa
5. Renomeie o Model para **"Professor"** (exatamente assim!)
6. Opcional: Personalize a aparência do Professor

### 5.2 Criar os Spawns

**SpawnLocation (Spawn Principal):**
1. Já existe um SpawnLocation padrão no Baseplate
2. Certifique-se de que está nomeado **"SpawnLocation"**

**PunishmentSpawn (Spawn do Castigo):**
1. **Insert** → **Part**
2. Renomeie para **"PunishmentSpawn"**
3. Posicione onde será a Sala do Castigo
4. Opcional: Deixe invisível (Transparency = 1)

### 5.3 Criar a Estrutura da Escola

**Dicas para o mapa:**
- Crie corredores e salas interligadas
- A Sala do Castigo pode ser subterrânea ou separada
- Certifique-se de que o Professor pode navegar (sem obstáculos intransponíveis)
- Use Parts ou meshes para criar paredes e móveis

---

## 6. TESTANDO O JOGO

### Teste Local (Roblox Studio)

1. Clique no botão **▶ Play** na aba Home
2. Verifique:
   - [ ] Tela de seleção de dificuldade aparece
   - [ ] Perguntas são exibidas após selecionar
   - [ ] Responder errado inicia perseguição
   - [ ] Professor se move em direção ao jogador
   - [ ] Ser pego teleporta para a Sala do Castigo
   - [ ] Timer de 3 minutos funciona
   - [ ] Botão de compra aparece no castigo

### Verificar Output

1. Vá em **View** → **Output**
2. Procure por mensagens como:
   - `[SetupRemotes] Todos os RemoteEvents criados com sucesso!`
   - `[GameManager] Sistema inicializado com sucesso!`
   - `[ProfessorAI] Sistema inicializado com sucesso!`

### Teste Multiplayer

1. **Test** → **Start** (selecione 2 players)
2. Teste com múltiplos jogadores para verificar:
   - Cada jogador tem seu próprio estado
   - Professor persegue apenas quem errou

---

## 7. SOLUÇÃO DE PROBLEMAS

### ❌ "Professor não se move"

**Causas possíveis:**
1. O Model não está nomeado "Professor"
2. Falta o Humanoid ou HumanoidRootPart
3. O mapa não tem NavMesh válido (obstáculos bloqueando)

**Solução:**
- Verifique se o Professor tem todos os componentes
- Simplifique o mapa para teste
- Verifique o Output por erros

### ❌ "Perguntas não aparecem"

**Causas possíveis:**
1. RemoteEvents não foram criados
2. GameUI não está em StarterGui
3. Erro no código

**Solução:**
- Verifique se SetupRemotes está em ServerScriptService
- Reinicie o jogo no Studio
- Verifique o Output por erros

### ❌ "Developer Product não funciona"

**Causas possíveis:**
1. Jogo não está publicado
2. ID do produto está errado
3. Testando no Studio (só funciona publicado)

**Solução:**
- Publique o jogo
- Verifique se o ID está correto no GameConfig
- Teste no jogo publicado, não no Studio

### ❌ "Erro: 'X' is not a valid member"

**Causa:**
Script tentando acessar algo que não existe ainda

**Solução:**
- Use `WaitForChild()` ao invés de acesso direto
- Verifique se o SetupRemotes é o primeiro script a executar

### ❌ "Jogador não teleporta para o castigo"

**Causas possíveis:**
1. Falta a Part "PunishmentSpawn"
2. Nome incorreto

**Solução:**
- Crie uma Part chamada exatamente "PunishmentSpawn"
- Posicione na Sala do Castigo

---

## 📝 NOTAS FINAIS

### Ordem de Execução dos Scripts

É importante que os scripts executem na ordem correta:

1. **SetupRemotes** - Cria todos os RemoteEvents
2. **GameConfig** e **MathQuestions** - Módulos carregados
3. **GameManager** - Inicia o sistema principal
4. **ProfessorAI** - Carrega a IA
5. **PunishmentSystem** - Sistema de castigo
6. **ProductHandler** - Handler de compras

### Dicas de Performance

- Mantenha o mapa otimizado
- Evite muitas Parts soltas
- Use Unions para objetos complexos
- Teste com múltiplos jogadores

### Próximos Passos (Opcional)

- Adicione sons para aumentar a tensão
- Crie mais mapas/fases
- Adicione power-ups para o jogador
- Crie um sistema de ranking

---

## 🆘 SUPORTE

Se encontrar problemas:
1. Verifique todos os nomes dos scripts/objects
2. Leia os erros no Output
3. Reinicie o Roblox Studio
4. Teste cada sistema separadamente

**Boa sorte com seu jogo! 🎮**
