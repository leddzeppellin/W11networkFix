# W11networkFix

![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue?logo=powershell&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D6?logo=windows&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

Ferramenta com interface gráfica para corrigir rapidamente os bugs de **compartilhamento de rede e descoberta de dispositivos** no Windows 10/11. Feita para técnicos de TI que precisam resolver o problema em várias máquinas de forma rápida e sem instalar nada.

> Desenvolvido por **Genius Info**

---

## ⚡ Execução rápida (recomendado)

Abra o **PowerShell** (não precisa ser como administrador — o script se eleva sozinho) e cole:

```powershell
irm tinyurl.com/w11networkfix | iex
```

Se aparecer erro de política de execução, rode antes:

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
```

<details>
<summary>Link completo (alternativa)</summary>

```powershell
irm "https://raw.githubusercontent.com/leddzeppellin/W11networkFix/main/W11networkFix.ps1" | iex
```
</details>

---

## 🖱️ Execução local (alternativa)

1. Baixe o arquivo `W11networkFix.ps1`
2. Clique com o botão direito → **Executar com PowerShell**
3. Aceite o prompt de administrador (UAC)

---

## 🛠️ O que a ferramenta faz

A interface executa 8 etapas, mostrando o status de cada uma em tempo real:

| # | Etapa | Ação |
|---|-------|------|
| 1 | NetBIOS sobre TCP/IP | Ativa o NetBIOS nas placas de rede |
| 2 | SMB 1.0 / CIFS | Habilita o recurso SMB 1.0 (necessário para alguns dispositivos antigos) |
| 3 | SMB Guest e Assinatura | Permite logon de convidado e desativa assinatura obrigatória |
| 4 | Perfil de rede | Muda a rede para **Particular** (Private) |
| 5 | Compartilhamento sem senha | Desativa a exigência de senha no compartilhamento |
| 6 | Firewall / Descoberta de Rede | Libera as regras de descoberta e compartilhamento |
| 7 | Serviços automáticos | Configura os serviços de rede para iniciar automaticamente |
| 8 | Cache DNS e Pilha IP | Limpa o cache DNS e reseta a pilha TCP/IP |

Ao final, oferece a opção de **reiniciar** para aplicar todas as configurações.

---

## ⚠️ Aviso de segurança

Este script **reduz intencionalmente** algumas proteções de rede (SMB 1.0, logon de convidado, compartilhamento sem senha) para resolver problemas de compartilhamento que o Windows 11 frequentemente apresenta.

**Use apenas em redes domésticas ou corporativas confiáveis.** Não é recomendado para máquinas conectadas a redes públicas.

O SMB 1.0 em particular é um protocolo antigo com vulnerabilidades conhecidas (ex: EternalBlue/WannaCry). Ative-o com consciência do risco.

---

## 💻 Compatibilidade

- Windows 10 (todas as versões)
- Windows 11 (todas as versões)
- PowerShell 5.1 ou superior (já vem no Windows)
- **Não requer** Python, .NET adicional ou qualquer instalação

---

## 📄 Licença

Distribuído sob a licença MIT. Veja [LICENSE](LICENSE) para mais detalhes.
