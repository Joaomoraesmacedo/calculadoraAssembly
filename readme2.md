# Calculadora Avançada em Assembly x86-64

Este projeto consiste em uma calculadora interativa desenvolvida em linguagem Assembly x86-64 (GAS) para Linux, agora com suporte a variáveis e funções personalizadas.

## Como instalar o GCC (caso não tenha)

Se o seu sistema ainda não tiver o GCC instalado, você pode instalá-lo utilizando o gerenciador de pacotes do seu terminal Linux:

No Ubuntu / Debian / Linux Mint:
* sudo apt update
* sudo apt install gcc

No Fedora / RHEL:
* sudo dnf install gcc

## Como compilar

Coloque ambos os arquivos (main2.s e funcoes2.s) na mesma pasta. 
Para compilar o código utilizando o GCC, execute o comando abaixo no terminal:

* gcc -no-pie -g main2.s funcoes2.s -o calculadora

## Como executar

Após gerar o executável, execute o programa com o comando:

* ./calculadora

## Como utilizar

Por funcionar como um REPL, o programa lê a expressão enviada, processa o cálculo (ou salva a variável/função), exibe o resultado e retorna imediatamente para o prompt aguardando uma nova instrução.
As expressões devem ser digitadas em uma única linha e totalmente juntas, sem qualquer espaço em branco entre os operandos e os operadores (exemplo: 3+3 ou x=10).

* Para encerrar o programa, digite a letra s e pressione Enter.
* Pressionar Enter com a linha vazia reinicia o prompt ">>> ".

## Variáveis e Funções (Novos Recursos)

Agora é possível salvar valores e expressões na memória (de a até z) para reutilizá-los em cálculos futuros.

### Trabalhando com Variáveis
Você pode atribuir um número a uma letra e depois usá-la em uma operação.
* Atribuir valor: a=5
* Usar em cálculo: a+10 (Resultado: 15)
* Usar duas variáveis: a*a (Resultado: 25)

### Trabalhando com Funções
Você pode criar funções de uma variável para executar fórmulas complexas de forma repetida.
* Criar função: f(x)=x^2
* Chamar função com número: f(5) (Resultado: 25)
* Chamar função com variável: f(a) (Resultado: 25, assumindo que a=5)

## Operações Disponíveis

### Dois Operandos (Formato: Numero1 -> Simbolo -> Numero2)

* Soma (+): 3+3
* Subtracao (-): 10-5
* Multiplicacao (*): 4*2
* Divisao (/): 10/2
* Potencia (^): 2^3
* Logaritmo (l): 8l2 (Calcula o logaritmo de 8 na base 2)
* Combinacao (c): 5c2
* Arranjo (a): 5a2

### Um Operando (Formato: Numero -> Simbolo)

* Fatorial (!): 5!
* Raiz Quadrada (r): 9r
* Inverso (i): 2i (Calcula 1 dividido por 2)
* Proximo Primo (p): 5p (Encontra o proximo numero primo maior ou igual a 5)