# 📋 Instruções de Instalação - Escape do Professor

## Pré-requisitos
- Roblox Studio instalado
- Conta Roblox com acesso a criação de jogos
- (Opcional) Conta de desenvolvedor para o Developer Product

---

## 🗺️ ETAPA 1: Criar o Mapa no Roblox Studio

### 1.1 Criar Novo Lugar
1. Abra o Roblox Studio
2. Clique em "New" → "Baseplate"
3. Salve o projeto com nome "Escape do Professor"

### 1.2 Criar as Áreas do Mapa

Você precisa criar 3 áreas principais:

#### Área 1: Escola Principal
- Crie uma estrutura de escola com paredes e corredores
- Adicione uma parte chamada **"SpawnLocation"** (onde jogadores nascem)
- Crie várias salas interconectadas

#### Área 2: Área de Perguntas
- Crie uma sala especial onde as perguntas aparecem
- Adicione uma parte chamada **"QuestionZone"**

#### Área 3: Sala do Castigo
- Crie uma sala separada (pode ser subterrânea)
- Adicione uma parte chamada **"PunishmentRoom"**
- Adicione um spawn dentro chamado **"PunishmentSpawn"**

### 1.3 Criar o Professor NPC
1. Insira um **Rig** (Insert → Rig → R6 ou R15)
2. Renomeie para **"Professor"**
3. Mova o Professor para **Workspace**
4. Adicione dentro do Professor:
   - Uma parte chamada **"HumanoidRootPart"** (já vem por padrão)
   - Certifique-se de ter o **Humanoid**

---

## 📁 ETAPA 2: Criar a Estrutura de Pastas

No Explorer do Roblox Studio, crie a seguinte estrutura:

### 2.1 Em ReplicatedStorage:
1. Clique com botão direito em **ReplicatedStorage**
2. Insert → Folder → Renomeie para **"Modules"**
3. Insert → Folder → Renomeie para **"RemoteEvents"**

### 2.2 Criar RemoteEvents:
Dentro da pasta "RemoteEvents", crie os seguintes RemoteEvents:
1. Clique direito → Insert Object → RemoteEvent
2. Crie estes RemoteEvents:
   - **AskQuestion** (servidor pergunta ao cliente)
   - **AnswerQuestion** (cliente responde ao servidor)
   - **StartChase** (inicia perseguição)
   - **StopChase** (para perseguição)
   - **SendToPunishment** (envia para castigo)
   - **ReleasePunishment** (libera do castigo)
   - **SelectDifficulty** (seleciona dificuldade)
   - **UpdateTimer** (atualiza timer do castigo)
   - **ShowUI** (mostra interface)

### 2.3 Criar RemoteFunctions:
Dentro da pasta "RemoteEvents", crie:
1. Clique direito → Insert Object → RemoteFunction
2. Crie:
   - **GetPlayerData**

---

## 📜 ETAPA 3: Adicionar os Scripts

### 3.1 Scripts do Servidor (ServerScriptService)

**IMPORTANTE:** Cole cada script como um novo Script em ServerScriptService

1. Clique direito em **ServerScriptService**
2. Insert → Script
3. Renomeie e cole o código correspondente:

| Arquivo | Nome do Script | Tipo |
|---------|---------------|------|
| GameManager.lua | GameManager | Script |
| ProfessorAI.lua | ProfessorAI | Script |
| PunishmentSystem.lua | PunishmentSystem | Script |
| ProductHandler.lua | ProductHandler | Script |

### 3.2 Módulos (ReplicatedStorage/Modules)

1. Clique direito na pasta **Modules**
2. Insert → ModuleScript
3. Renomeie e cole o código:

| Arquivo | Nome do ModuleScript |
|---------|---------------------|
| MathQuestions.lua | MathQuestions |
| GameConfig.lua | GameConfig |

### 3.3 Interface (StarterGui)

1. Clique direito em **StarterGui**
2. Insert → ScreenGui
3. Renomeie para **"GameUI"**
4. Dentro do ScreenGui, Insert → LocalScript
5. Renomeie para **"GameUIScript"**
6. Cole o código de **GameUI.lua**

### 3.4 Scripts do Jogador (StarterPlayerScripts)

1. Clique direito em **StarterPlayerScripts**
2. Insert → LocalScript
3. Renomeie para **"PlayerController"**
4. Cole o código de **PlayerController.lua**

---

## 💰 ETAPA 4: Configurar Developer Product (Opcional)

### 4.1 Criar o Developer Product
1. Publique seu jogo primeiro (File → Publish to Roblox)
2. Vá para https://create.roblox.com
3. Selecione seu jogo
4. Vá em "Monetization" → "Developer Products"
5. Crie um novo produto:
   - Nome: "Sair do Castigo"
   - Preço: 5 Robux
   - Descrição: "Saia imediatamente da Sala do Castigo!"
6. Copie o **Product ID**

### 4.2 Atualizar o Código
1. Abra o ModuleScript **GameConfig**
2. Substitua o valor de `ESCAPE_PRODUCT_ID` pelo ID do seu produto

---

## ✅ ETAPA 5: Testar o Jogo

1. Clique em **Play** no Roblox Studio
2. Verifique se:
   - A interface de seleção de dificuldade aparece
   - As perguntas são exibidas
   - O Professor se move corretamente
   - A Sala do Castigo funciona
   - O timer está funcionando

---

## 🐛 Solução de Problemas

### Professor não se move:
- Verifique se o Professor tem Humanoid
- Verifique se PathfindingService está funcionando
- Certifique-se de que o mapa tem NavMesh válido

### Perguntas não aparecem:
- Verifique os RemoteEvents
- Confira se o GameUI está em StarterGui

### Developer Product não funciona:
- O jogo precisa estar publicado
- Verifique se o Product ID está correto
- Teste no jogo publicado, não no Studio

---

## 📞 Suporte

Se tiver dúvidas, revise cada etapa cuidadosamente.
Todos os scripts estão comentados para facilitar o entendimento!
