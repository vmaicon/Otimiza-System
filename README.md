# Otimiza System

## Requisitos gerais

Os scripts deste repositorio foram validados para Windows PowerShell e exigem:

1. Abrir o PowerShell como Administrador.
2. Executar os arquivos com `ExecutionPolicy Bypass`, porque o sistema pode bloquear scripts `.ps1` nao assinados.

## Executando o script `limpar-claude-code.ps1`

O script foi validado e o erro de sintaxe foi corrigido. Para executa-lo corretamente no Windows, ainda existem dois requisitos de ambiente:

1. Abrir o PowerShell como Administrador.
2. Executar o arquivo com `ExecutionPolicy Bypass`, porque o sistema pode bloquear scripts `.ps1` nao assinados.

Use este comando:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\limpar-claude-code.ps1
```

## Observacoes

- Se o PowerShell for aberto sem permissao de administrador, o proprio script interrompe a execucao.
- Se o arquivo for executado apenas com `./limpar-claude-code.ps1`, o Windows PowerShell pode bloquear a execucao por politica de seguranca.

## Executando o script `otimizar-sistema.ps1`

O script foi validado e o erro de parse na configuracao do `.wslconfig` foi corrigido. Para executa-lo, use:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\otimizar-sistema.ps1
```

Esse script faz as seguintes alteracoes:

1. Desativa a hibernacao.
2. Ajusta o pagefile para 2048 MB a 4096 MB.
3. Cria ou atualiza o arquivo `.wslconfig`.
4. Reinicia o WSL2.

## Observacoes sobre `otimizar-sistema.ps1`

- Se o PowerShell nao estiver elevado, o script interrompe a execucao antes de alterar o sistema.
- O ajuste do pagefile so e aplicado totalmente apos reiniciar o computador.
- O comando `wsl --shutdown` encerra o WSL2; o Docker Desktop volta a iniciar o ambiente quando necessario.