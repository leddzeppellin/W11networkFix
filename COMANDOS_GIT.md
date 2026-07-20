# Como subir para o GitHub — passo a passo

Você tem os 4 arquivos prontos na pasta `W11networkFix`:

- `W11networkFix.ps1`  (o script principal, URL já configurada)
- `README.md`
- `LICENSE`
- `.gitignore`

Escolha **um** dos dois métodos abaixo.

---

## Método 1 — Pelo site do GitHub (mais simples, sem instalar nada)

1. Acesse https://github.com/new
2. Em **Repository name**, digite: `W11networkFix`
3. Marque **Public**
4. **NÃO** marque "Add a README" (você já tem um)
5. Clique em **Create repository**
6. Na página seguinte, clique em **uploading an existing file**
7. Arraste os 4 arquivos da pasta `W11networkFix` para a área de upload
8. Clique em **Commit changes**

Pronto. O comando de execução já vai funcionar:

```powershell
irm "https://raw.githubusercontent.com/leddzeppellin/W11networkFix/main/W11networkFix.ps1" | iex
```

---

## Método 2 — Pela linha de comando (git)

Primeiro crie o repositório vazio em https://github.com/new
(nome `W11networkFix`, **Public**, sem README).

Depois abra o PowerShell **na pasta W11networkFix** e cole os comandos:

```powershell
cd "CAMINHO\PARA\W11networkFix"

git init
git add .
git commit -m "Primeira versao - W11networkFix v2.0"
git branch -M main
git remote add origin https://github.com/leddzeppellin/W11networkFix.git
git push -u origin main
```

> Na primeira vez o Git vai pedir para você fazer login na conta do GitHub (abre uma janela do navegador). Isso é normal.

---

## Atualizações futuras

Quando quiser publicar uma nova versão do script, edite o arquivo e rode:

```powershell
git add .
git commit -m "Descricao da mudanca"
git push
```

O comando `irm | iex` sempre vai baixar a versão mais recente automaticamente.

---

## Dica: link curto (opcional)

Para ficar igual ao Chris Titus (`irm christitus.com/win | iex`), você precisaria de um domínio próprio redirecionando para o link raw. Sem domínio, use o link completo do GitHub — funciona igual, só é mais comprido.
