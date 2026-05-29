;TITTLE EN ESTA AREA SE ENCUENTRA EL TITUTLO DEL PROGRAMA

INCLUDE 'emu8086.inc'

DATOS SEGMENT ;SEGMENT - PSEUDO OPERADOR QUE NO GENERA CODIGO DE MAQUINA
    
    
    
;AQUI SE PONEN LAS VARIABLEEEEEEEEEEEEEEEEEEEEES
;

nave db 15
posx dw 150
posy dw 140 
vidas db 5  
tamanonave dw 4
bala db 15
posbalax dw 0
posbalay dw 0
tamanobalaalto dw 4
tamanobalaancho dw 2 
banderabala db 0
iteracionesbala dW 0
alien db 10
posalienx dw 100,120,140,160,180,100,120,140,160,180,100,120,140,160,180,100,120,140,160,180
posalieny dw 50,50,50,50,50,70,70,70,70,70,90,90,90,90,90,110,110,110,110,110             
tamanoalienalto dw 4
tamanoalienancho dw 2
alienvidas db 20 dup(2) 
win db 15  
direccionalien db 1
retrasoalien db 4 
maxaliens DW 20
rangomovimiento dw 5
posalienxinicial dw 100, 120, 140, 160, 180, 100, 120, 140, 160, 180, 100, 120, 140, 160, 180, 100, 120, 140, 160, 180
balasalienx dw 20 dup(0)
balasalieny dw 20 dup(0)
balasalienactivas db 20 dup(0)
tamanobalaalienalto dw 4
tamanobalaalienancho dw 2
colorbalalien db 12
retardobalasalien db 20 dup(3)    
velocidadbalasalien db 50
contadorbalasactivas db 0
           








DATOS   ENDS          ;CADA SEGMENTO DESDE TERMINARSE CON LA SIGUIENTE SETENCIA NOMBRE SEG.ENDS




PILA    SEGMENT                  
        
        DW      64      DUP(0)    
        

PILA    ENDS


CODIGO  SEGMENT
    
INICIO  PROC FAR        ;ESTE PROCEDIMIENTO ES DEL TIPO FAR POQUE CUEANDO TERMINE 
                        ;REGRESARA EL CONTROL AL DOS  
                        ;EXISTEN DOS ARIBUTOS NEAR Y FAR
                        ;NEAR - CORRESPONDE A PROCEDIMIENTOS O ETIQUETAS DEFINIDAS
                        ;EN EL SEGMENTO SOLO CAMBIA IP
                        ;FAR - PROCEDIMIENTOS O ETIQUETAS DEFINIDOS EN OTRO
                        ;SEGMENTOS, CAMBIA IP Y EL SEGMENTO DE CODIGO (CS)        
        
        PUSH    DS      ;AL EJECUTARSE EL PROGRAMA LOS GUARDA EN DS LA DIRECCION
        MOV     AX, 0   ;DEL SEGMENTO PREFIJO DEL PROGRAMA Y ESTA SE GUARDA EN EL
        PUSH    AX      ;STACK PARA REGRESAR EL CONTROL AL DOS AL TERMINO DEL PROGRAMA
                        ;PSP es una zona de un archivo com o exe de 256 bytes que se utiliza
                        ;para almacenar la cola de ordenes resguardar ciertos valores, etc
                        
        MOV     AX, DATOS ;SE CARGA EN DS LA DIRECCION DE INICIO DEL SEGMENTO DE DATOS
        MOV     DS, AX    ;DEL PROGRAMA
        MOV     ES, AX
        MOV   AX, 0A000h
        MOV   ES, AX
        
                            
;
;
;
    ;COLOCAR EL CODIGO DEL PROGRAMA EN ESTA SECCION

    
    MOV AL, 13h
    MOV AH, 0
    INT 10h     

    
START: 
    mov  ax, 0003h      
    int  10h

    GOTOXY 20, 5
    
    PRINT 'BIENVENIDO AL MEJOR JUEGO'
    
    GOTOXY 20, 12
    PRINT 'SPACE INVADERS'
    
    GOTOXY 20, 15
    PRINT 'Elije dificultad'
    
    GOTOXY 20,16
    PRINT '1) FACIL'
    
    
    GOTOXY 20,17
    PRINT '2) MEDIO'
    
    
    GOTOXY 20,18
    PRINT '3) DIFICIL'
    
    
    
    MOV AH,00h
    INT 16h 
    
    CMP AL, '1'
    JE FACIL
    CMP AL, '2'
    JE MEDIO
    CMP AL, '3'
    JE DIFICIL
    
    
FACIL:
    MOV MAXALIENS, 5
    JMP SIGUE
    
MEDIO:
    MOV MAXALIENS, 10
    JMP SIGUE
    
DIFICIL:
    MOV MAXALIENS, 20
    JMP SIGUE 

SIGUE:    
    MOV AL, 13h
    MOV AH, 0
    INT 10h     
 
    call DibujarNave
    call DibujarAlien
    

    
Movimiento:
     
    MOV AH,01h
    INT 16h
    
    JZ NOTECLA 
    
    MOV AH,00h
    INT 16h 

    CMP AL, 'a'
    JE IZQUIERDA
    CMP AL, 'A'
    JE IZQUIERDA
    CMP AL, 'd'
    JE DERECHA
    CMP AL, 'D'
    JE DERECHA 
    
    CMP AL, ' '
    JE DISPARAR 
    
NOTECLA:

SINMOVIMIENTO:
    call DibujarNave
    
    CMP [banderabala], 0
    JE SKIPBALA
    CALL EliminarBala 
    
    DEC [iteracionesbala]
    JNZ REDIBUJARBALA 
    MOV [iteracionesbala], 2
    MOV AX, [posbalay]
    DEC AX
    MOV [posbalay], AX
    CMP AX, 0
    JL RESETBALA
    CALL EliminarBala
    
    call ColisionBalaNave

ALIENVIVO:
    CALL DibujarAlien            ; redibujar alien con vida restante
    JMP DESPUESDECOLISION
NOLEDIO:
    ; sin golpe, dibujar la bala normalmente
    CALL DibujarBala
    JMP DESPUESDECOLISION

DESPUESDECOLISION: 
    JMP CONTARBALA

REDIBUJARBALA:
    call DibujarBala
    
CONTARBALA:
                   
SKIPBALA:      
    call DisparoAlienRandom 
    mov   si, 0  
    
    
ProcesaBalasAlien:
    MOV   AX, [maxaliens]
    CMP   SI, AX
    JGE   FinBalasAlien

    MOV   AL, [balasalienactivas + SI]
    CMP   AL, 0
    JE    NextBalaAlien

    ; Verificar si es momento de mover esta bala
    DEC   [retardobalasalien + SI]
    CMP   [retardobalasalien + SI], 0
    JNZ   SoloDibujar              ; Si no es 0, solo dibujar sin mover

    ; Resetear contador de retraso
    MOV   AL, [velocidadbalasalien]
    MOV   [retardobalasalien + SI], AL

    ; Eliminar bala de posicion anterior
    PUSH  SI
    CALL  EliminarBalaAlien
    POP   SI

    ; Mover la bala hacia abajo
    MOV   BX, SI
    SHL   BX, 1
    INC   [balasalieny + BX]

    ; Verificar si la bala sale de la pantalla
    MOV   AX, [balasalieny + BX]
    CMP   AX, 190
    JG    ResetBalaAlien
    
    ; Dibujar en nueva posición
    PUSH  SI
    CALL  DibujarBalaAlien
    POP   SI
    JMP   NextBalaAlien

SoloDibujar:
    ; Solo redibujar sin mover
    PUSH  SI
    CALL  DibujarBalaAlien
    POP   SI
    JMP   NextBalaAlien

ResetBalaAlien:
    MOV   [balasalienactivas + SI], 0
    MOV   AL, [velocidadbalasalien]
    MOV   [retardobalasalien + SI], AL  ; Resetear el contador
    DEC   [contadorbalasactivas]

NextBalaAlien:
    INC   SI
    JMP   ProcesaBalasAlien

FinBalasAlien:

call ColisionBalaAlienNave
CALL MoverAlien    
JMP Movimiento
    
IZQUIERDA:
    call EliminarNave
    cmp [posx], 0
    jle SINMOVIMIENTO
    dec [posx]
    jmp SINMOVIMIENTO
DERECHA:
    call EliminarNave
    MOV AX, [posx]
    ADD AX, [tamanonave]
    CMP AX, 320
    JGE SINMOVIMIENTO
    INC [posx]
    JMP SINMOVIMIENTO
    
             
    
    
DISPARAR:
    CMP [banderabala], 0
    JNE MOVIMIENTO        ; si ya hay bala en vuelo, salir

    MOV [banderabala], 1  ; activar disparo

    ; X inicial: centrada sobre la nave
    MOV AX, [posx]
    ADD AX, [tamanonave]
    SUB AX, [tamanobalaancho]
    MOV [posbalax], AX

    ; Y inicial: justo encima de la nave
    MOV AX, [posy]
    SUB AX, [tamanobalaalto]
    MOV [posbalay], AX

    MOV [iteracionesbala], 255  

    call DibujarBala      ; pintar la bala en su posicion inicial
    JMP SINMOVIMIENTO

VICTORY:
    call EliminarAlien
    
    MOV DX, 132
    MOV CX,90
    call DibujarGanaste
    


ResetBala:
    MOV  [banderabala], 0
    JMP SkipBala        
;    
         
;
;

;return to operanting system
                             ;POR CADA PUNTO DE SALIDA EN EL PROCEDIMIENTO SE DEBE INCLUIR UNA INSTRUCCION DE RETORNO RET.
        
INICIO  ENDP                            ;INIDICAMOS FIN DE PROCEDIMIENTO INICIO

CODIGO  ENDS   

DibujarNave PROC NEAR
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    MOV   SI, 0                ; contador de filas (y-relative)
RowLoop:
    ; calculamos offset de la fila actual: (posY + SI)*320 + posX
    MOV   AX, [posy]
    ADD   AX, SI
    MOV   BX, 320
    MUL   BX                    ; AX = (posY+SI)*320
    ADD   AX, [posx]            ; AX = base + posX
    MOV   DI, AX

    MOV   CX, [tamanonave]       ; CL = ancho
ColLoop:
    MOV   AL, [nave]
    STOSB                       ; ES:[DI] = AL; DI++
    LOOP  ColLoop

    INC   SI                    ; siguiente fila
    CMP   SI, [tamanonave]       ;hemos pintado todas?
    JL    RowLoop

    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    
    RET
DibujarNave ENDP


EliminarNave PROC NEAR
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    MOV   SI, 0                ; contador de filas (y-relative)
RowLoop1:
    ; calculamos offset de la fila actual: (posY + SI)*320 + posX
    MOV   AX, [posy]
    ADD   AX, SI
    MOV   BX, 320
    MUL   BX                    ; AX = (posY+SI)*320
    ADD   AX, [posx]            ; AX = base + posX
    MOV   DI, AX

    MOV   CX, [tamanonave]       ; CL = ancho
ColLoop1:
    MOV   AL, 0
    STOSB                       ; ES:[DI] = AL; DI++
    LOOP  ColLoop1

    INC   SI                    ; siguiente fila
    CMP   SI, [tamanonave]       ;hemos pintado todas?
    JL    RowLoop1

    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    
    RET    
    
    
EliminarNave ENDP
   
                 
DibujarBala PROC NEAR

    push ax
    push bx
    push cx
    push dx
    push si
    push di

    MOV   SI, 0                ; contador de filas (y-relative)
RowLoopBala:
    ; calculamos offset de la fila actual: (posY + SI)*320 + posX
    MOV   AX, [posbalay]
    ADD   AX, SI
    MOV   BX, 320
    MUL   BX                    ; AX = (posY+SI)*320
    ADD   AX, [posbalax]            ; AX = base + posX
    MOV   DI, AX

    MOV   CX, [tamanobalaancho]       ; CL = ancho
ColLoopBala:
    MOV   AL, [bala]
    STOSB                       ; ES:[DI] = AL; DI++
    LOOP  ColLoopBala

    INC   SI                    ; siguiente fila
    CMP   SI, [tamanobalaalto]       ;hemos pintado todas?
    JL    RowLoopBala

    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    
    RET 
                         
                
DibujarBala ENDP

         

EliminarBala PROC NEAR
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    MOV   SI, 0                ; contador de filas (y-relative)
RowLoopBala1:
    ; calculamos offset de la fila actual: (posY + SI)*320 + posX
    MOV   AX, [posbalay]
    ADD   AX, SI
    MOV   BX, 320
    MUL   BX                    ; AX = (posY+SI)*320
    ADD   AX, [posbalax]            ; AX = base + posX
    MOV   DI, AX

    MOV   CX, [tamanobalaancho]       ; CL = ancho
ColLoopBala1:
    MOV   AL, 0
    STOSB                       ; ES:[DI] = AL; DI++
    LOOP  ColLoopBala1

    INC   SI                    ; siguiente fila
    CMP   SI, [tamanobalaalto]       ;hemos pintado todas?
    JL    RowLoopBala1

    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    
    RET 
    
EliminarBala ENDP

DibujarAlien PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH BP
    
    XOR BP, BP            ; BP = contador de aliens (0-19)
    
DibujoAlien:
    ; Verificar si el alien esta vivo
    MOV SI, BP
    MOV AL, [alienvidas + SI]
    CMP AL, 0
    JE NEXT
    
    ; Obtener posici0n del alien
    MOV SI, BP
    SHL SI, 1             ; SI = BP * 2 (porque son words)
    
    MOV BX, [posalieny + SI]
    MOV CX, [posalienx + SI]
    
    ; Dibujar el alien
    XOR DI, DI
RowLoopAlien:
    MOV AX, BX
    ADD AX, DI
    PUSH BX
    MOV BX, 320
    MUL BX
    POP BX
    ADD AX, CX
    MOV SI, AX
    
    PUSH CX
    MOV CX, [tamanoalienancho]
ColLoopAlien:
   MOV AL, [alien]
    MOV ES:[SI], AL
    INC SI
    LOOP ColLoopAlien
    POP CX
    
    INC DI
    CMP DI, [tamanoalienalto]
    JL RowLoopAlien
NEXT: 
    INC BP
    MOV AX, [maxaliens]
    CMP BP, AX
    JL DibujoAlien
    
    POP BP
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DibujarAlien ENDP

EliminarAlien PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH BP
    
    XOR BP, BP            ; BP = contador de aliens (0-4)
    
EliminoAlien:
    ; Obtener posicion del alien (vivo o muerto, borrar todo)
    MOV SI, BP
    SHL SI, 1             ; SI = BP * 2
    
    MOV BX, [posalieny + SI]
    MOV CX, [posalienx + SI]
    
    ; Borrar el alien
    XOR DI, DI
FilaEliAlien:
    MOV AX, BX
    ADD AX, DI
    PUSH BX
    MOV BX, 320
    MUL BX
    POP BX
    ADD AX, CX
    MOV SI, AX
    
    PUSH CX
    MOV CX, [tamanoalienancho]
ColumnaEliAlien:
    MOV AL, 0
    MOV ES:[SI], AL
    INC SI
    LOOP ColumnaEliAlien
    POP CX
    
    INC DI
    CMP DI, [tamanoalienalto]
    JL FilaEliAlien
    
    INC BP
    CMP BP, maxaliens
    JL EliminoAlien
    
    POP BP
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
EliminarAlien ENDP

DibujarGanaste PROC NEAR
    
    MOV   AX, 0003h
    INT   10h

    
    MOV   AH, 06h      ; scroll up, limpia todo
    MOV   AL, 00h
    MOV   BH, 07h      ; color de fondo/texto
    MOV   CX, 0000h
    MOV   DX, 184Fh    ; de (0,0) a (24,79)
    INT   10h

    
    GOTOXY 35, 10
    PRINT 'GANASTE'
    
    MOV   AH, 00h
    INT   16h 
    

    
    MOV AX, 4C00h
    INT 21h
    
DibujarGanaste ENDP
DibujarPerdiste PROC NEAR
        
    MOV   AX, 0003h
    INT   10h

    
    MOV   AH, 06h      ; scroll up, limpia todo
    MOV   AL, 00h
    MOV   BH, 07h      ; color de fondo/texto
    MOV   CX, 0000h
    MOV   DX, 184Fh    ; de (0,0) a (24,79)
    INT   10h

    
    GOTOXY 35, 10
    PRINT 'PERDISTE'
    
    MOV   AH, 00h
    INT   16h 
    

    
    MOV AX, 4C00h
    INT 21h
    
REINICIAR:
        JMP START

    
DibujarPerdiste ENDP

MoverAlien PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    
    ; Control de velocidad
    DEC [retrasoalien]
    CMP [retrasoalien], 0
    JNZ NOMOVER
    
    MOV [retrasoalien], 254    ; Velocidad ajustada
    
    CALL EliminarAlien
    
    ; Mover todos los aliens
    XOR SI, SI                 ; SI = contador de aliens
MOVELOOP:
    MOV BX, SI
    SHL BX, 1                  ; BX = SI * 2
    
    MOV AL, [direccionalien]
    CBW                        ; Extender AL a AX
    MOV DX, [posalienx + BX]
    ADD DX, AX
    MOV [posalienx + BX], DX
    
    INC SI
    MOV AX, [maxaliens]
    CMP SI, AX
    JL MOVELOOP
    
    ; Verificar si algun alien llega a su limite de movimiento
    XOR SI, SI
CHECKLIMITS:
    MOV BX, SI
    SHL BX, 1
    
    ; Obtener posicion actual y posicion inicial
    MOV AX, [posalienx + BX]      ; Posicion actual
    MOV CX, [posalienxinicial + BX] ; Posicion inicial
    
    ; Calcular diferencia desde posicion inicial
    SUB AX, CX                     ; AX = posicion actual - posicion inicial
    
    ; Verificar si llega al limite izquierdo (-5 pixeles)
    CMP AX, -5
    JLE CAMBIARDERECHA
    
    ; Verificar si llego al limite derecho (+5 pixeles)
    CMP AX, 5
    JGE CAMBIARIZQUIERDA
    
    INC SI
    MOV AX, [maxaliens]
    CMP SI, AX
    JL CHECKLIMITS
    JMP CONTINUAR
    
CAMBIARDERECHA:
    MOV [direccionalien], 1
    JMP CONTINUAR
    
CAMBIARIZQUIERDA:
    MOV [direccionalien], -1
    
CONTINUAR:
    CALL DibujarAlien
    
NOMOVER:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
MoverAlien ENDP


ColisionBalaNave PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH BP

    XOR SI, SI            ; indice del alien
    XOR BP, BP            ; contador de aliens vivos

ColisionLoop:
    MOV AL, [alienvidas + SI]
    CMP AL, 0
    JE SiguienteAlien      ; si ya esta muerto, pasar

    ; obtener posicion del alien SI
    MOV BX, SI
    SHL BX, 1
    MOV CX, [posalienx + BX]
    MOV DX, [posalieny + BX]

    ; comparar con bala en eje X
    MOV AX, [posbalax]
    CMP AX, CX
    JL SiguienteAlien
    MOV AX, CX
    ADD AX, [tamanoalienancho]
    CMP [posbalax], AX
    JGE SiguienteAlien

    ; eje Y
    MOV AX, [posbalay]
    CMP AX, DX
    JL SiguienteAlien
    MOV AX, DX
    ADD AX, [tamanoalienalto]
    CMP [posbalay], AX
    JGE SiguienteAlien

    ; COLISION DETECTADA
    DEC [alienvidas + SI]
    CALL EliminarBala
    MOV [banderabala], 0

    ; si todavia tiene vidas, considerarlo vivo
    MOV AL, [alienvidas + SI]
    CMP AL, 0
    JNE SiguienteAlien

    ; alien muerto completamente, borramos
    CALL EliminarAlien

SiguienteAlien:
    ; despu3s de la posible baja, contamos vivos
    MOV AL, [alienvidas + SI]
    CMP AL, 0
    JE Continuar1
    INC BP

Continuar1:
    INC SI 
    MOV AX, [maxaliens]
    CMP SI, AX
    JL ColisionLoop

    ; si ya no quedan aliens vivos
    CMP BP, 0
    JNE NoVictoria
    JMP VICTORY

NoVictoria:
    POP BP
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
ColisionBalaNave ENDP

DisparoAlienRandom PROC NEAR
    PUSH AX 
    PUSH BX 
    PUSH CX 
    PUSH DX 
    PUSH SI 
    PUSH DI
    
    
    CMP [contadorbalasactivas], 2
    JGE FinDisparo 
    
    ; Usa el contador de retraso como "reloj" de disparo
    MOV AL, [retrasoalien]
    CMP AL, 250
    JNE FinDisparo

    ; Generar numero aleatorio usando el reloj del sistema
    MOV AH, 2Ch
    INT 21h              ; DL = centesimas de segundo (0-99)
    
    ; Convertir a rango 0-19 para seleccionar alien
    MOV AX, DX
    AND AX, 0FFh         ; Asegurar que solo usamos DL
    MOV BL, byte ptr [maxaliens]  ; Dividir entre 5 (nUmero de aliens)
    DIV BL               ; AH = residuo (0-4)
    MOV AL, AH           ; Mover residuo a AL
    XOR AH, AH           ; Limpiar AH
    MOV SI, AX           ; SI = alien aleatorio (0-4)
    
    ; Intentar hasta 5 veces encontrar un alien vivo
    MOV CX,[maxaliens]            ; Contador de intentos
    
BuscarAlienVivo:
    ; ¿Alien vivo?
    MOV AL, [alienvidas + SI]
    CMP AL, 0
    JE SiguienteIntento
    
    ; ¿Ya tiene bala activa?
    MOV AL, [balasalienactivas + SI]
    CMP AL, 1
    JE SiguienteIntento
    
    ; ¡Alien encontrado! Crear bala
    MOV BX, SI
    SHL BX, 1
    
    ; Posicion X: centro del alien
    MOV AX, [posalienx + BX]     ; Posicion X del alien
    ADD AX, 1                     ; Agregar 1 para centrar (ancho alien = 2)
    SUB AX, 1                     ; Restar 1 porque ancho bala = 2
    MOV [balasalienx + BX], AX   ; Resultado: bala centrada en alien
    
    ; Posicion Y: justo debajo del alien
    MOV AX, [posalieny + BX]
    ADD AX, [tamanoalienalto]
    MOV [balasalieny + BX], AX
    
    ; Activar bala
    MOV [balasalienactivas + SI], 1
    MOV AL, [velocidadbalasalien]
    MOV [retardobalasalien + SI], AL
    
    INC [contadorbalasactivas] 
    JMP FinDisparo
    
SiguienteIntento:
    INC SI
    CMP SI, maxaliens
    JL NoResetearSI
    MOV SI, 0            ; Si llegamos a 5, volver a 0
NoResetearSI:
    LOOP BuscarAlienVivo ; Decrementar CX y seguir buscando
    
FinDisparo:
    POP DI 
    POP SI 
    POP DX 
    POP CX 
    POP BX 
    POP AX
    RET
DisparoAlienRandom ENDP


DibujarBalaAlien PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV  BX, SI
    SHL  BX, 1                 ; BX = SI*2 ? OFFSET EN BALASALIENX/Y

    XOR  SI, SI                ; SI = FILA (0…ALTO–1)
RowBalaAlien:
    MOV  AX, [balasalieny + BX] ; AX = Y BASE
    ADD  AX, SI                 ; AX = Y + FILA
    MOV  DX, AX                 ; DX = Y+FILA
    MOV  AX, DX
    MOV  CX, 320
    MUL  CX                     ; DX:AX = (Y+FILA)*320
    ADD  AX, [balasalienx + BX] ; AX = OFFSET LÍNEA + X BASE
    MOV  DI, AX                 ; ES:DI = INICIO DE PÍXEL

    MOV  CX, [tamanobalaalienancho]
ColbalaAlien:
    MOV  AL, [colorbalalien]
    STOSB                       
    LOOP ColbalaAlien

    INC  SI
    CMP  SI, [tamanobalaalienalto]
    JL   RowBalaAlien

    POP  DI
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
DibujarBalaAlien ENDP

EliminarBalaAlien PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV  BX, SI
    SHL  BX, 1                 ; BX = SI*2 ? OFFSET EN BALASALIENX/Y

    XOR  SI, SI                ; SI = FILA (0…ALTO–1)
RowBalaAlien1:
    MOV  AX, [balasalieny + BX] ; AX = Y BASE
    ADD  AX, SI                 ; AX = Y + FILA
    MOV  DX, AX                 ; DX = Y+FILA
    MOV  AX, DX
    MOV  CX, 320
    MUL  CX                     ; DX:AX = (Y+FILA)*320
    ADD  AX, [balasalienx + BX] ; AX = OFFSET LÍNEA + X BASE
    MOV  DI, AX                 ; ES:DI = INICIO DE PÍXEL

    MOV  CX, [tamanobalaalienancho]
ColbalaAlien1:
    MOV  AL, 0
    STOSB                       
    LOOP ColbalaAlien1

    INC  SI
    CMP  SI, [tamanobalaalienalto]
    JL   RowBalaAlien1

    POP  DI
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
EliminarBalaAlien ENDP

ColisionBalaAlienNave PROC NEAR
    PUSH    AX
    PUSH    BX
    PUSH    CX
    PUSH    DX
    PUSH    SI
    PUSH    DI
    PUSH    BP

    MOV     SI, 0
ColisionLoop1: 
    MOV     AX, [maxaliens]
    CMP     SI, AX
    JGE     FinColision1

    ; ¿BALA ACTIVA?
    MOV     AL, [balasalienactivas + SI]
    CMP     AL, 0
    JE      NextColision1

    ; CALCULA OFFSET BX = SI*2 PARA ACCEDER A X/Y
    MOV     BX, SI
    SHL     BX, 1

    ; COMPROBAR SOLAPAMIENTO
    MOV     AX, [balasalienx + BX]  ; AX = BULLET X
    CMP     AX, [posx]              ; BULLET LEFT < NAVE RIGHT?
    JL      NextColision1
    MOV     DX, [posx]
    ADD     DX, [tamanonave]
    CMP     [balasalienx + BX], DX  
    JGE     NextColision1

    ; COMPROBAR SOLAPAMIENTO
    MOV     AX, [balasalieny + BX]  ; AX = BULLET Y
    CMP     AX, [posy]              ; BULLET TOP < NAVE BOTTOM?
    JL      NextColision1
    MOV     DX, [posy]
    ADD     DX, [tamanonave]
    CMP     [balasalieny + BX], DX
    JGE    NextColision1


    PUSH    SI
      CALL  EliminarBalaAlien
    POP     SI
    MOV     [balasalienactivas + SI], 0
    DEC     [contadorbalasactivas]


    DEC     [vidas]
    ; Aquicontador de vidas


    CALL    EliminarNave


    CALL    DibujarNave


    CMP     [vidas], 0
    JNE     NextColision1
   
    JMP    DibujarPerdiste
    


NextColision1:
    INC     SI
    JMP     ColisionLoop1

FinColision1:
    POP     BP
    POP     DI
    POP     SI
    POP     DX
    POP     CX
    POP     BX
    POP     AX
    RET
ColisionBalaAlienNave ENDP

    

        END INICIO
          
          
 
               



