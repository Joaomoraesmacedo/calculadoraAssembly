.section .data
    um_float_f:    .double 1.0          
    dez_float:     .double 10.0         
    seis_zeros:    .double 1000000.0    

.section .text
    .global imprimir_string
    .global ler_string
    .global string_para_float
    .global float_para_string
    .global op_soma
    .global op_subtracao
    .global op_multiplicacao
    .global op_divisao
    .global op_raiz
    .global op_inverso
    .global op_potencia
    .global op_logaritmo
    .global op_fatorial
    .global op_arranjo
    .global op_combinacao
    .global op_primo
    .global sair_programa
    .global obter_endereco_var
    .global executar_funcao



#FUNÇÕES DE ENTRADA E SAÍDA 


imprimir_string:
    pushq %rbp
    movq %rsp, %rbp
    movq %rdi, %rsi        
    xorq %rdx, %rdx        

loop_tamanho_string:
    movq %rsi, %r11        
    addq %rdx, %r11        
    cmpb $0, (%r11)        
    je realizar_escrita
    incq %rdx
    jmp loop_tamanho_string

realizar_escrita:
    movq $1, %rax          
    movq $1, %rdi          
    syscall
    movq %rbp, %rsp
    popq %rbp
    ret

ler_string:
    movq $0, %rax          
    movq %rsi, %rdx        
    movq %rdi, %rsi        
    movq $0, %rdi          
    syscall
    ret

sair_programa:
    movq $60, %rax         
    xorq %rdi, %rdi
    syscall


# CONVERSÃO DE DADOS

string_para_float:
    pushq %rbp
    movq %rsp, %rbp
    xorq %rax, %rax        
    xorq %rcx, %rcx        
    pxor %xmm0, %xmm0      
    xorq %r9, %r9          
    
    # Verifica se o primeiro caractere é um sinal de menos '-'
    movzbq (%rdi), %r8
    cmpb $45, %r8b
    jne loop_analise_int
    movq $1, %r9           
    incq %rcx              

loop_analise_int:
    # Lê a parte inteira 
    movq %rdi, %r11        
    addq %rcx, %r11        
    movzbq (%r11), %r8     
    
    cmpb $46, %r8b         # Ponto '.'
    je inicio_analise_frac
    cmpb $0, %r8b          # Fim da string
    je analise_concluida
    cmpb $10, %r8b         # Enter
    je analise_concluida
    cmpb $13, %r8b         
    je analise_concluida
    cmpb $48, %r8b         # 0 - 9
    jl analise_concluida
    cmpb $57, %r8b
    jg analise_concluida
    
    subb $48, %r8b         
    imulq $10, %rax
    addq %r8, %rax
    incq %rcx
    jmp loop_analise_int

inicio_analise_frac:
    cvtsi2sd %rax, %xmm0   
    incq %rcx              
    movsd dez_float(%rip), %xmm2 

loop_analise_frac:

    movq %rdi, %r11        
    addq %rcx, %r11        
    movzbq (%r11), %r8     

    cmpb $48, %r8b
    jl analise_frac_concluida
    cmpb $57, %r8b
    jg analise_frac_concluida
    
    subb $48, %r8b
    cvtsi2sd %r8, %xmm1    
    divsd %xmm2, %xmm1     
    addsd %xmm1, %xmm0     
    mulsd dez_float(%rip), %xmm2 
    incq %rcx
    jmp loop_analise_frac

analise_concluida:
    cvtsi2sd %rax, %xmm0

analise_frac_concluida:
    cmpq $1, %r9
    jne string_para_float_sair
    pxor %xmm1, %xmm1
    subsd %xmm0, %xmm1
    movsd %xmm1, %xmm0

string_para_float_sair:
    movq %rbp, %rsp
    popq %rbp
    ret

float_para_string:
    pushq %rbp
    movq %rsp, %rbp
    pushq %r12
    pushq %r13
    movq %rdi, %r12        
    
    # Verifica se o número é negativo
    pxor %xmm1, %xmm1
    ucomisd %xmm1, %xmm0
    jae float_positivo
    
    # Processa número negativo
    movb $45, (%r12)       
    incq %r12
    pxor %xmm1, %xmm1
    subsd %xmm0, %xmm1     
    movsd %xmm1, %xmm0

float_positivo:
    cvttsd2si %xmm0, %rax  
    xorq %rcx, %rcx        
    movq $10, %r13         

loop_div_int:
    # Divide sucessivamente por 10 e guarda os restos na pilha
    xorq %rdx, %rdx
    divq %r13              
    addq $48, %rdx         
    pushq %rdx             
    incq %rcx
    cmpq $0, %rax
    jne loop_div_int

loop_desempilhar_int:
    # Retira os dígitos da pilha e escreve no buffer
    popq %rdx
    movb %dl, (%r12)       
    incq %r12
    loop loop_desempilhar_int

    
    movb $46, (%r12)       
    incq %r12
    
    # Retira a parte fracionária
    cvttsd2si %xmm0, %rax
    cvtsi2sd %rax, %xmm1
    subsd %xmm1, %xmm0     
    
   
    movsd seis_zeros(%rip), %xmm1
    mulsd %xmm1, %xmm0
    cvttsd2si %xmm0, %rax
    cmpq $0, %rax
    jge frac_positiva
    negq %rax              

frac_positiva:
    movq $6, %rcx

loop_div_frac:
    # Divide por 10 e empilha os restos decimais
    xorq %rdx, %rdx
    divq %r13
    addq $48, %rdx
    pushq %rdx
    decq %rcx
    cmpq $0, %rcx
    jne loop_div_frac

    movq $6, %rcx

loop_desempilhar_frac:
    # Desempilha os decimais para o buffer
    popq %rdx
    movb %dl, (%r12)
    incq %r12
    loop loop_desempilhar_frac

    movb $0, (%r12)       
    popq %r13
    popq %r12
    movq %rbp, %rsp
    popq %rbp
    ret


# OPERAÇÕES MATEMÁTICAS BÁSICAS 

op_soma:
    addsd %xmm6, %xmm5
    ret

op_subtracao:
    subsd %xmm6, %xmm5
    ret

op_multiplicacao:
    mulsd %xmm6, %xmm5
    ret

op_divisao:
    divsd %xmm6, %xmm5
    ret

op_raiz:
    sqrtsd %xmm5, %xmm5
    ret

op_inverso:
    movsd um_float_f(%rip), %xmm0
    divsd %xmm5, %xmm0
    movsd %xmm0, %xmm5
    ret



op_potencia:
    # Trata caso especial se a base (xmm5) for zero
    pxor %xmm7, %xmm7
    ucomisd %xmm7, %xmm5
    je potencia_base_zero
    
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
    
    # Carrega operandos na FPU
    movsd %xmm6, -16(%rbp)
    fldl -16(%rbp)
    movsd %xmm5, -8(%rbp)
    fldl -8(%rbp)
    fyl2x
    
    # Separa parte inteira e fracionária
    fld %st(0)
    frndint
    fsubr %st, %st(1)
    fxch
    f2xm1
    fld1
    faddp
    fscale
    fstp %st(1)
    
    # Recupera o resultado para XMM
    fstpl -8(%rbp)
    movsd -8(%rbp), %xmm5
    movq %rbp, %rsp
    popq %rbp
    ret

potencia_base_zero:
    ucomisd %xmm7, %xmm6
    jne fim_potencia_zero     
    movsd um_float_f(%rip), %xmm5 

fim_potencia_zero:
    ret

op_logaritmo:
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
    
    # Mudança de base
    fld1                   
    movsd %xmm5, -8(%rbp)
    fldl -8(%rbp)          
    fyl2x                  
    fld1                   
    movsd %xmm6, -16(%rbp)
    fldl -16(%rbp)         
    fyl2x                  
    fdivp                  
    
    # Devolve o resultado
    fstpl -8(%rbp)
    movsd -8(%rbp), %xmm5
    movq %rbp, %rsp
    popq %rbp
    ret

op_fatorial:
    # Converte o número para inteiro e multiplica
    cvttsd2si %xmm5, %rcx  
    movq $1, %rax          
    cmpq $1, %rcx          
    jle fat_fim

fat_loop:
    imulq %rcx, %rax       
    decq %rcx
    cmpq $1, %rcx
    jg fat_loop

fat_fim:
    cvtsi2sd %rax, %xmm5
    ret

op_arranjo:
    # A(n, r) = n! / (n-r)!
    cvttsd2si %xmm5, %rcx  
    cvttsd2si %xmm6, %rdx  
    movq %rcx, %r8         
    subq %rdx, %r8
    movq $1, %rax          
    cmpq %r8, %rcx
    jle arr_fim

arr_loop:
    imulq %rcx, %rax       
    decq %rcx
    cmpq %r8, %rcx
    jg arr_loop

arr_fim:
    cvtsi2sd %rax, %xmm5   
    ret

op_combinacao:
    # C(n, r) = A(n, r) / r!
    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
    
    movsd %xmm6, -8(%rbp)
    call op_arranjo        
    movsd %xmm5, -16(%rbp)
    
    movsd -8(%rbp), %xmm5
    call op_fatorial       
    
    movsd %xmm5, %xmm1     
    movsd -16(%rbp), %xmm5 
    divsd %xmm1, %xmm5     
    
    movq %rbp, %rsp
    popq %rbp
    ret

op_primo:
    # Encontra o próximo número primo maior ou igual ao argumento
    cvttsd2si %xmm5, %rcx    
    cmpq $1, %rcx            
    jle menor_que_dois      
    incq %rcx                
    jmp primo_busca_loop

menor_que_dois:
    movq $2, %rcx            
    jmp achou_primo         

primo_busca_loop:
    movq $2, %rsi            

testa_divisor:
    movq %rcx, %rax
    xorq %rdx, %rdx          
    divq %rsi                
    cmpq $0, %rdx            
    je nao_e_primo          
    incq %rsi                
    movq %rsi, %rax
    imulq %rsi, %rax         
    jc achou_primo          
    cmpq %rcx, %rax          
    jbe testa_divisor       

achou_primo:
    cvtsi2sd %rcx, %xmm5     
    ret

nao_e_primo:
    incq %rcx                
    jmp primo_busca_loop



# MANIPULAÇÃO DE VARIÁVEIS E FUNÇÕES 

obter_endereco_var:
    
    pushq %rbp
    movq %rsp, %rbp
    cmpb $97, %dil
    jl var_invalida
    cmpb $122, %dil
    jg var_invalida
    subb $97, %dil         
    movzbq %dil, %rax      
    
    imulq $32, %rax

    movq $memoria_az, %rcx 
    addq %rcx, %rax        
    movq %rbp, %rsp
    popq %rbp
    ret

var_invalida:
    xorq %rax, %rax
    movq %rbp, %rsp
    popq %rbp
    ret

executar_funcao:
    # Salva o estado atual, carrega a fórmula guardada e executa
    pushq %rbp
    movq %rsp, %rbp
    movzbl func_param_ativo(%rip), %eax
    pushq %rax
    movsd func_arg_ativo(%rip), %xmm7
    subq $8, %rsp
    movsd %xmm7, (%rsp)
    call obter_endereco_var

    cmpq $0, %rax
    je func_falhou
    movb 1(%rax), %dl
    movb %dl, func_param_ativo(%rip)   
    movsd %xmm0, func_arg_ativo(%rip)   
    
    
    subq $64, %rsp
    movq $buffer_in, %rsi
    movq %rsp, %rdi
    movq $64, %rcx
    
meu_loop_copia_1:
    movb (%rsi), %r10b
    movb %r10b, (%rdi)
    incq %rsi
    incq %rdi
    decq %rcx
    cmpq $0, %rcx
    jne meu_loop_copia_1

    # Copia a fórmula para o buffer_in
    movq %rax, %rsi
    addq $8, %rsi
    movq $buffer_in, %rdi

copia_exec_loop:
    movb (%rsi), %dl
    movb %dl, (%rdi)
    incq %rsi
    incq %rdi
    cmpb $0, %dl
    jne copia_exec_loop
    
    # Chama o processador principal para avaliar a fórmula
    movq $buffer_in, %rsi
    call calculadora_normal
    movsd %xmm5, %xmm0      
    
    # Restaura o buffer_in da pilha
    movq %rsp, %rsi
    movq $buffer_in, %rdi
    movq $64, %rcx
    
meu_loop_copia_2:
    movb (%rsi), %r10b
    movb %r10b, (%rdi)
    incq %rsi
    incq %rdi
    decq %rcx
    cmpq $0, %rcx
    jne meu_loop_copia_2

    # Restaura os argumentos originais e encerra
    addq $64, %rsp
    movsd (%rsp), %xmm7
    movsd %xmm7, func_arg_ativo(%rip)
    addq $8, %rsp
    popq %rax
    movb %al, func_param_ativo(%rip)
    jmp func_sucesso

func_falhou:
    pxor %xmm0, %xmm0       

func_sucesso:
    movq %rbp, %rsp
    popq %rbp
    ret
