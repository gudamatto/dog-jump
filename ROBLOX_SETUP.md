# 🐶 DOG-JUMP — Roblox Edition

Esta pasta contém a primeira implementação jogável do DOG-JUMP para Roblox Studio, com câmera em terceira pessoa.

## Estrutura no Roblox Studio

Crie os objetos abaixo e cole o conteúdo dos arquivos correspondentes:

| Arquivo no repositório | Local no Roblox Studio | Tipo |
|---|---|---|
| `roblox/ReplicatedStorage/DogJumpConfig.lua` | ReplicatedStorage | ModuleScript |
| `roblox/ServerScriptService/DogJumpServer.server.lua` | ServerScriptService | Script |
| `roblox/StarterPlayer/StarterPlayerScripts/DogJumpClient.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |

## Como executar

1. Instale e abra o Roblox Studio.
2. Crie uma experiência Baseplate.
3. Crie os três scripts nos locais indicados e copie o conteúdo.
4. Em **Game Settings > Security**, habilite **Enable Studio Access to API Services** para testar o salvamento de moedas e melhorias.
5. Publique a experiência para sua conta Roblox e teste com **Play**.

## O que já está implementado

- Câmera padrão em terceira pessoa.
- Percurso de telhados com obstáculos e moedas.
- Pulo por teclado e botão de toque.
- T-Rex perseguidor.
- Loja com bandana, superpulo e escudo.
- Moedas no placar e persistência por DataStore.
- Validação de compras no servidor.

## Observações da primeira versão

- Os personagens e o cenário são montados com peças nativas do Roblox; a arte final do cachorrinho e do T-Rex será refinada numa próxima etapa.
- O escudo bloqueia uma captura do T-Rex.
- O salvamento de DataStore exige experiência publicada e acesso à API habilitado no Studio.
- O código é uma base inicial para teste; ajuste a dificuldade, espaçamento e colisões após testar no Roblox Studio.

Créditos do jogo original: **João Pedro — JOAOJPG8 🎮**
