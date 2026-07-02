.section .data
    # Constantes e mensagens de interface
    um_float:      .double 1.0
    msg_prompt:    .asciz ">>> "
    msg_nl:        .asciz "\n"
    
    # Mensagens de erro
    msg_err_div0:  .asciz "Erro: Nao e possivel realizar a operacao (Divisao por zero)!\n"
    msg_err_int:   .asciz "Erro: Os operandos devem ser inteiros e nao-negativos!\n"
    msg_err_neg:   .asciz "Erro: O operando nao pode ser negativo para esta operacao!\n"
    msg_err_nr:    .asciz "Erro: O primeiro operando (n) deve ser maior ou igual ao segundo (r)!\n"
    msg_err_log:   .asciz "Erro: O logaritmando deve ser > 0 e a base deve ser > 0 e diferente de 1!\n"
    msg_err_op:    .asciz "Erro: Operacao nao reconhecida ou erro de digitacao!\n"
    msg_var_err:   .asciz "Erro: Variavel invalida, inexistente ou vazia!\n"

.section .bss
    .comm buffer_in, 64
    .comm buffer_op1, 32
    .comm buffer_op2, 32
    .comm operacao, 2
    .comm buffer_out, 64
    
    # Variáveis globais 
    .global memoria_az
    .comm memoria_az, 832
    
    .global func_param_ativo
    .comm func_param_ativo, 1
    
    .global func_arg_ativo
    .comm func_arg_ativo, 8

.section .text
    .global main
    .global calculadora_normal

main:
    pushq %rbp
    movq %rsp, %rbp

loop_principal:
    # Imprime o prompt ">>>"
    movq $msg_prompt, %rdi
    call imprimir_string

    # Lê a string digitada pelo usuário
    movq $buffer_in, %rdi
    mov $64, %rsi
    call ler_string

    # Verifica saída ou linha vazia
    movq $buffer_in, %rsi
    movb (%rsi), %al
    
    cmpb $10, %al          # Enter (linha vazia)
    je loop_principal
    
    cmpb $115, %al         # Letra 's' (sair)
    je fim_programa

    # Zera registradores para o scanner de atribuição
    xorq %rcx, %rcx
    xorq %r8, %r8          # Flag para identificar parênteses '('
    xorq %r9, %r9          # Posição do sinal de igual '='

loop_scanner:
    # Percorre a string procurando '=' ou '(' 
    movq %rsi, %r11        
    addq %rcx, %r11        
    movb (%r11), %al       
    
    cmpb $0, %al           # Fim da string
    je fim_scanner
    cmpb $10, %al          # Enter
    je fim_scanner
    cmpb $40, %al          # '('
    jne verificar_igual
    movq $1, %r8           #  encontrou '('

verificar_igual:
    cmpb $61, %al          # '='
    jne proximo_scanner
    movq %rcx, %r9         # Salva a posição do '='

proximo_scanner:
    incq %rcx
    jmp loop_scanner

fim_scanner:
    cmpq $0, %r9           # Se não encontrou '=', é um cálculo normal
    je calculadora_normal 
    cmpq $1, %r8           # Se tem '=' e '(', é atribuição de função
    je atribuicao_funcao  

    # Atribuição de variável 
    movb (%rsi), %dil      
    call obter_endereco_var
    cmpq $0, %rax
    je erro_variavel
    pushq %rax             # Salva o endereço da variável na pilha

    # Prepara o ponteiro para a string do valor (após o '=')
    movq %rsi, %rdi
    addq %r9, %rdi
    addq $1, %rdi

    call string_para_float 
    popq %rax              
    movb $1, (%rax)        
    movsd %xmm0, 8(%rax)   # Salva o valor convertido no offset 8
    jmp loop_principal

atribuicao_funcao:
    movb (%rsi), %dil      
    call obter_endereco_var
    cmpq $0, %rax
    je erro_variavel
    movb $2, (%rax)        # Marca como função (tipo 2)
    movb 2(%rsi), %r10b    # Pega o parâmetro dentro dos parênteses 
    movb %r10b, 1(%rax)    # Salva o parâmetro no offset 1
    
    # Prepara o ponteiro para a fórmula (dps do '=')
    movq %rsi, %rcx
    addq %r9, %rcx
    addq $1, %rcx

    # Prepara o ponteiro destino na memória (offset 8)
    movq %rax, %rdx
    addq $8, %rdx

copia_formula_loop:
    # Copia a string da fórmula caractere por caractere
    movb (%rcx), %r10b
    cmpb $10, %r10b        # Ignora Enter
    je fim_copia_formula
    cmpb $13, %r10b        # Ignora 
    je fim_copia_formula
    cmpb $0, %r10b         # Fim da string
    je fim_copia_formula

    movb %r10b, (%rdx)     # Copia o caractere
    incq %rcx
    incq %rdx
    jmp copia_formula_loop

fim_copia_formula:
    movb $0, (%rdx)        # Adiciona o terminador nulo final
    jmp loop_principal

erro_variavel:
    movq $msg_var_err, %rdi
    call imprimir_string
    jmp loop_principal

calculadora_normal:
    movq $buffer_op1, %rdi       
    xorq %rcx, %rcx

    # Limpar a operação anterior do buffer
    movq $operacao, %r8
    movb $0, (%r8)

analisar_op1:
    movb (%rsi), %al             
    cmpb $10, %al          # Enter
    je fim_analise_precoce
    cmpb $0, %al           # Fim de string
    je fim_analise_precoce
    cmpb $32, %al          # Ignora espaços em branco
    je pula_char1

    cmpq $0, %rcx          # Verifica se já começamos a ler o OP1
    jne op1_em_andamento

    cmpb $97, %al          # Inicia com letra (variável/função)
    jge copia_op1
    jmp copia_op1

op1_em_andamento:
    movq $buffer_op1, %r8
    movb (%r8), %r8b
    cmpb $97, %r8b         # Verifica se o primeiro caractere era letra
    jl op1_eh_numero

op1_eh_letra:
    cmpq $1, %rcx
    jne op1_funcao
    cmpb $40, %al          # Se for '(', é uma chamada de função
    je copia_op1
    jmp achou_operacao     # Se não for '(', encerra o OP1 (ex: a+5)

op1_funcao:
    cmpb $41, %al          # ')' fecha a chamada da função
    je fecha_funcao
    jmp copia_op1

fecha_funcao:
    # Copia ')' e prepara para buscar o próximo operador
    movb %al, (%rdi)
    inc %rdi
    inc %rcx
    inc %rsi

busca_operador_pos_funcao:
    # Pula espaços para encontrar o operador após a função
    movb (%rsi), %al
    cmpb $10, %al
    je fim_analise_precoce
    cmpb $0, %al
    je fim_analise_precoce
    cmpb $32, %al
    je pula_busca_op
    jmp achou_operacao

pula_busca_op:
    inc %rsi
    jmp busca_operador_pos_funcao

op1_eh_numero:
    cmpb $46, %al          # Se for ponto decimal
    je copia_op1
    cmpb $48, %al
    jl achou_operacao      # Menor que '0', é operador
    cmpb $57, %al
    jg achou_operacao      # Maior que '9', é operador
    jmp copia_op1

copia_op1:
    # Copia o caractere para o buffer do OP1
    movb %al, (%rdi)             
    inc %rdi                     
    inc %rcx

pula_char1:
    inc %rsi                     
    jmp analisar_op1           

fim_analise_precoce:
    movb $0, (%rdi)
    jmp fim_analise

achou_operacao:
    # Guarda o operador e isola o OP1 com um terminador
    movb $0, (%rdi)              
    movq $operacao, %rdi         
    movb %al, (%rdi)             
    movb $0, 1(%rdi)             
    inc %rsi                     
    
    # Prepara para pegar o segundo número
    movq $buffer_op2, %rdi       

analisar_op2:
    # Copia o restante da linha para o OP2 até achar um Enter ou Zero
    movb (%rsi), %al             
    cmpb $10, %al                
    je fim_analise
    cmpb $13, %al                
    je pula_char2
    cmpb $32, %al                
    je pula_char2
    cmpb $0, %al                 
    je fim_analise
    
    movb %al, (%rdi)             
    inc %rdi

pula_char2:
    inc %rsi
    jmp analisar_op2

fim_analise:
    movb $0, (%rdi)              
    
    # Processa e converte o OP1
    movq $buffer_op1, %rdi
    movb (%rdi), %al
    cmpb $0, %al
    je erro_op
    cmpb $40, 1(%rdi)      # Verifica se tem '(' no OP1 (chamada de função)
    je chamada_funcao_op1

    cmpb $97, %al          # Letra 'a'
    jl op1_numero
    cmpb $122, %al         # Letra 'z'
    jg op1_numero

    # É uma variável. Verifica se é o parâmetro ativo da função local
    movq $func_param_ativo, %rcx
    cmpb (%rcx), %al
    jne op1_var_global
    movq $func_arg_ativo, %rcx
    movsd (%rcx), %xmm5    # Carrega argumento local
    jmp carregou_op1

op1_var_global:
    # Carrega variável global da memória
    movb %al, %dil
    call obter_endereco_var
    cmpq $0, %rax
    je erro_variavel
    cmpb $1, (%rax)        # Verifica se é variável 
    jne erro_variavel
    movsd 8(%rax), %xmm5
    jmp carregou_op1

chamada_funcao_op1:
    movb (%rdi), %bl       # Guarda nome da função
    addq $2, %rdi          # Pula a letra da função e o '('
    xorq %rcx, %rcx

limpa_parentese_op1:
    movq %rdi, %r11        
    addq %rcx, %r11        
    movb (%r11), %al       
    
    cmpb $41, %al          # ')'
    je fecha_parentese_op1
    incq %rcx
    jmp limpa_parentese_op1

fecha_parentese_op1:
    movq %rdi, %r11        
    addq %rcx, %r11        
    movb $0, (%r11)        
    
    pushq %rbx
    call string_para_float   
    popq %rbx
    movb %bl, %dil
    call executar_funcao
    movsd %xmm0, %xmm5     # Resultado da função fica em xmm5
    jmp carregou_op1

op1_numero:
    movq $buffer_op1, %rdi
    call string_para_float
    movsd %xmm0, %xmm5

carregou_op1:
    # Verifica se é uma operação de apenas um número (Fatorial, Raiz, etc)
    movq $operacao, %rbx         
    movb (%rbx), %al             
    cmpb $0, %al
    je fim_calculo

    cmpb $33, %al          # '!'
    je valida_fatorial
    cmpb $114, %al         # 'r'
    je valida_raiz
    cmpb $105, %al         # 'i'
    je valida_inverso
    cmpb $112, %al         # 'p'
    je valida_primo

    # Processa e converte o OP2
    movq $buffer_op2, %rdi
    movb (%rdi), %al
    cmpb $0, %al
    je erro_op
    cmpb $40, 1(%rdi)      # Verifica '(' para função no OP2
    je chamada_funcao_op2
    
    cmpb $97, %al
    jl op2_numero
    cmpb $122, %al
    jg op2_numero

    # Verifica se o OP2 é parâmetro ativo de função
    movq $func_param_ativo, %rcx
    cmpb (%rcx), %al
    jne op2_var_global
    movq $func_arg_ativo, %rcx
    movsd (%rcx), %xmm6
    jmp carregou_op2

op2_var_global:
    # Carrega variável global da memória para OP2
    movb %al, %dil
    call obter_endereco_var
    cmpq $0, %rax
    je erro_variavel
    cmpb $1, (%rax)
    jne erro_variavel
    movsd 8(%rax), %xmm6
    jmp carregou_op2

chamada_funcao_op2:
    # Extrai argumento e executa função no OP2
    movb (%rdi), %bl
    addq $2, %rdi
    xorq %rcx, %rcx

limpa_parentese_op2:
    movq %rdi, %r11        
    addq %rcx, %r11        
    movb (%r11), %al       

    cmpb $41, %al          # ')'
    je fecha_parentese_op2
    incq %rcx
    jmp limpa_parentese_op2

fecha_parentese_op2:
    movq %rdi, %r11        
    addq %rcx, %r11        
    movb $0, (%r11)        
    
    pushq %rbx
    call string_para_float
    popq %rbx
    movb %bl, %dil
    call executar_funcao
    movsd %xmm0, %xmm6     # Resultado da função fica em xmm6
    jmp carregou_op2

op2_numero:
    movq $buffer_op2, %rdi
    call string_para_float
    movsd %xmm0, %xmm6

carregou_op2:
    # Encaminha para a operação matemática correta com dois operandos
    movq $operacao, %rbx         
    movb (%rbx), %al             
    
    cmpb $43, %al          # '+'
    je chama_soma
    cmpb $45, %al          # '-'
    je chama_subtracao
    cmpb $42, %al          # '*'
    je chama_multiplicacao
    cmpb $47, %al          # '/'
    je valida_divisao
    cmpb $94, %al          # '^'
    je chama_potencia
    cmpb $108, %al         # 'l'
    je valida_logaritmo
    cmpb $99, %al          # 'c'
    je valida_comb_arr
    cmpb $97, %al          # 'a'
    je valida_comb_arr
    
    jmp erro_op


# VALIDAÇÕES 

valida_divisao:
    # Garante que não dividiremos por zero
    pxor %xmm7, %xmm7            
    ucomisd %xmm7, %xmm6         
    je erro_div0                
    call op_divisao
    jmp fim_calculo

valida_fatorial:
    # Garante que é positivo e inteiro
    pxor %xmm7, %xmm7            
    ucomisd %xmm7, %xmm5
    jb erro_int                 
    
    cvttsd2si %xmm5, %eax
    cvtsi2sd %eax, %xmm7
    ucomisd %xmm7, %xmm5
    jne erro_int                
    
    call op_fatorial
    jmp fim_calculo

valida_raiz:
    # Garante que não fazemos raiz de número negativo
    pxor %xmm7, %xmm7            
    ucomisd %xmm7, %xmm5
    jb erro_negativo            
    call op_raiz
    jmp fim_calculo

valida_inverso:
    # Garante que OP1 não é zero (1 / 0)
    pxor %xmm7, %xmm7
    ucomisd %xmm7, %xmm5
    je erro_div0
    call op_inverso
    jmp fim_calculo

valida_primo:
    call op_primo
    jmp fim_calculo

chama_potencia:
    call op_potencia
    jmp fim_calculo

valida_logaritmo:
    # Garante logaritmando > 0 e base > 0 e base != 1
    pxor %xmm7, %xmm7
    ucomisd %xmm7, %xmm5
    jbe erro_log                
    ucomisd %xmm7, %xmm6
    jbe erro_log                
    movsd um_float(%rip), %xmm7
    ucomisd %xmm7, %xmm6
    je erro_log                 
    
    call op_logaritmo
    jmp fim_calculo

valida_comb_arr:
    # Valida N e R (positivos, inteiros e N >= R)
    movzbl %al, %r11d            
    pxor %xmm7, %xmm7
    
    ucomisd %xmm7, %xmm5
    jb erro_int
    cvttsd2si %xmm5, %eax
    cvtsi2sd %eax, %xmm7
    ucomisd %xmm7, %xmm5
    jne erro_int
    
    pxor %xmm7, %xmm7
    ucomisd %xmm7, %xmm6
    jb erro_int
    cvttsd2si %xmm6, %eax
    cvtsi2sd %eax, %xmm7
    ucomisd %xmm7, %xmm6
    jne erro_int
    
    ucomisd %xmm6, %xmm5
    jb erro_nr
    
    cmpl $99, %r11d        # Verifica se é combinação 'c'
    je chama_combinacao
    
    call op_arranjo
    jmp fim_calculo
    


chama_combinacao:
    call op_combinacao
    jmp fim_calculo

chama_soma:          
    call op_soma
    jmp fim_calculo

chama_subtracao:     
    call op_subtracao
    jmp fim_calculo

chama_multiplicacao: 
    call op_multiplicacao
    jmp fim_calculo



# TRATAMENTO DE ERROS 

erro_div0:     
    movq $msg_err_div0, %rdi
    call imprimir_string
    jmp loop_principal

erro_int:      
    movq $msg_err_int, %rdi
    call imprimir_string
    jmp loop_principal

erro_negativo: 
    movq $msg_err_neg, %rdi
    call imprimir_string
    jmp loop_principal

erro_nr:       
    movq $msg_err_nr, %rdi
    call imprimir_string
    jmp loop_principal

erro_log:      
    movq $msg_err_log, %rdi
    call imprimir_string
    jmp loop_principal

erro_op:       
    movq $msg_err_op, %rdi
    call imprimir_string
    jmp loop_principal




fim_calculo:
    # Pega o resultado (xmm5), converte para string e imprime
    movsd %xmm5, %xmm0
    movq $buffer_out, %rdi
    call float_para_string
    
    movq $buffer_out, %rdi
    call imprimir_string      
    
    movq $msg_nl, %rdi
    call imprimir_string      
    
    jmp loop_principal         

fim_programa:
    # Restaura pilha e finaliza
    movq %rbp, %rsp
    popq %rbp
    call sair_programa
    