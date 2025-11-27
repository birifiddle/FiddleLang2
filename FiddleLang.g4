grammar FiddleLang;

// ----------------------------------------------------
// PARSER RULES (Regras de Sintaxe)
// ----------------------------------------------------

// Regra inicial: um programa é uma sequência de comandos
programa: comando+ EOF ;

// Um comando pode ser uma declaração, atribuição, estrutura de controle, ou I/O
comando
    : declaracao
    | atribuicao
    | se_estrutura
    | repeticao_estrutura
    | leitura
    | impressao
    ;

// REQUISITO: Deve ter 3 tipos de variáveis [cite: 9]
tipo: KW_INT | KW_DEC | KW_TXT ;

// 1. DECLARAÇÃO
declaracao: tipo ID (',' ID)* PONTO_VIRGULA ;

// 2. ATRIBUIÇÃO (REQUISITO: As atribuições também devem ser realizadas [cite: 16])
atribuicao: ID ASSIGN expressao PONTO_VIRGULA ;

// 3. PRECEDÊNCIA DE EXPRESSÕES (REQUISITO: Precedência correta [cite: 14, 15])
// Isso garante que Multiplicação/Divisão (* /) sejam avaliadas antes de Adição/Subtração (+ -)
// 

expressao
    // Prioridade mais baixa: Adição e Subtração
    : expressao OP_AD expressao
    // Prioridade média: Multiplicação e Divisão
    | expressao OP_MULT expressao
    // Prioridade mais alta: Elementos básicos (ID, números, parênteses)
    | fator
    ;

// Este bloco fator é necessário para o ANTLR v4 criar a precedência automaticamente (em vez de usar a recursão esquerda manual)
fator
    : ID
    | INT
    | DECIMAL  // REQUISITO: Aceitar números decimais [cite: 20]
    | STRING
    | '(' expressao ')'
    ;


// 4. ESTRUTURAS DE CONTROLE (REQUISITO: if-else e duas de repetição [cite: 12, 13])

// IF-ELSE
se_estrutura: KW_IF '(' expressao_booleana ')' bloco (KW_ELSE bloco)? ;

// ESTRUTURAS DE REPETIÇÃO (Escolhi WHILE e FOR)
repeticao_estrutura
    : KW_WHILE '(' expressao_booleana ')' bloco
    | KW_FOR '(' (atribuicao | PONTO_VIRGULA) expressao_booleana PONTO_VIRGULA (atribuicao | PONTO_VIRGULA) ')' bloco
    ;

// Bloco de código
bloco: CHAVE_ABRE comando* CHAVE_FECHA ;

// Regra simplificada de expressão booleana (usada em if e while)
expressao_booleana: expressao OP_COMP expressao ;

// 5. I/O (REQUISITO: Comandos de leitura e impressão [cite: 18])
leitura: KW_LEIA PARENTESES_ABRE ID (',' ID)* PARENTESES_FECHA PONTO_VIRGULA ;
impressao: KW_ESCREVA PARENTESES_ABRE (expressao | STRING) (',' (expressao | STRING))* PARENTESES_FECHA PONTO_VIRGULA ;


// ----------------------------------------------------
// LEXER RULES (Tokens)
// ----------------------------------------------------

// PALAVRAS-CHAVE (Keywords)
KW_INT: 'FiddleInt' ;
KW_DEC: 'FiddleDec' ;
KW_TXT: 'FiddleTxt' ;

KW_IF: 'if' ;
KW_ELSE: 'else' ;
KW_WHILE: 'while' ;
KW_FOR: 'for' ;
KW_LEIA: 'leiaFiddle' ;
KW_ESCREVA: 'escrevaFiddle' ;

// OPERADORES E SÍMBOLOS
OP_AD: '+' | '-' ;
OP_MULT: '*' | '/' ;
OP_COMP: '<' | '>' | '<=' | '>=' | '==' | '!=' ;
ASSIGN: '=' ;

PONTO_VIRGULA: ';' ;
VIRGULA: ',' ;
PARENTESES_ABRE: '(' ;
PARENTESES_FECHA: ')' ;
CHAVE_ABRE: '{' ;
CHAVE_FECHA: '}' ;

// IDENTIFICADORES E LITERAIS
ID: [a-zA-Z] [a-zA-Z0-9]* ;
INT: [0-9]+ ;
// REQUISITO: Decimais (o '?' torna a parte decimal opcional se a implementação fosse mais estrita, mas aqui focamos na precisão)
DECIMAL: [0-9]+ '.' [0-9]+ ;
STRING: '"' (~["\r\n])* '"' ;

// REQUISITO: Espaços em branco, tabs e enter devem ser eliminados [cite: 21]
WS: [ \t\r\n]+ -> skip ;
