.586
.MODEL FLAT, C

;************************************ SOLUCIÓ BASE *****************************************************

; Funcions definides en C
printChar_C PROTO C, value:SDWORD
gotoxy_C PROTO C, value:SDWORD, value1: SDWORD
getch_C PROTO C


;Subrutines cridades des de C
public C showCursor, showPlayer, showBoard, moveCursor, moveCursorContinuous, putPiece, CheckAround
                         
;Variables utilitzades - declarades en C
extern C row: DWORD, col: DWORD, rowScreen: DWORD, colScreen: DWORD, rowScreenIni: DWORD, colScreenIni: DWORD 
extern C carac: BYTE, tecla: BYTE, colCursor: DWORD, rowCursor: DWORD, player: DWORD, mBoard: BYTE, pos: DWORD, neighbors:DWORD
extern C insert:DWORD
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Descripció de les variables
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; carac:		Variable on s'emmagatzema el caràcter a imprimir per pantalla
; tecla:		Variable on s'emmagatzema el caràcter llegit del teclat
; player:		Variable que indica el jugador al que correspon el torn
; mBoard:		Matriu de 10x10 enters que conté l'estat del tauler de joc
; pos:			Índex per a accedir a la matriu mBoard (calculat per calcIndex)
; neighbors:	Indica el nombre de veïns de la casella on està el cursor
; row:			Valor numèric de la fila on estem realitzant la jugada (0-9)
; col:			Valor numèric de la columna on estem realitzant la jugada (0-9)
; rowCursor:	Valor numèric de la fila on volem posar el cursor (0-9)
; colCursor:	Valor numèric de la columna on volem posar el cursor (0-9)
; rowScreen:	Fila on volem posicionar el cursor a la pantalla.
; colScreen:	Columna on volem posicionar el cursor a la pantalla.
; rowScreenIni:	Fila de la primera posició de la matriu a la pantalla.
; colScreenIni:	Columna de la primera posició de la matriu a la pantalla.
; insert		indica si s'ha produït una inserció de fitxa al tauler
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Les subrutines que heu de modificar per la pràctica nivell bàsic son:
; showCursor, showPlayer, showBoard, moveCursor, moveCursorContinuous, calcIndex, CheckAround, putPiece
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

.code   
   
;;Macros que guardan y recuperan de la pila los registros de proposito general de la arquitectura de 32 bits de Intel    

Push_all macro
	
	push eax
   	push ebx
    push ecx
    push edx
    push esi
    push edi
endm


Pop_all macro

	pop edi
   	pop esi
   	pop edx
   	pop ecx
   	pop ebx
   	pop eax
endm
   
   


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; ATENCIÓ: NO PODEU MODIFICAR AQUESTA RUTINA.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Situar el cursor en una fila i una columna de la pantalla
; en funció de la fila i columna indicats per les variables colScreen i rowScreen
; cridant a la funció gotoxy_C.
;
;Ús de la funció:
;Per fer ús de la funció gotoxy cal guardar els valors de rowScreen,colScreen i després fer la crida
;ex:
;  mov [rowScreen],eax	;carrega el valor de eax a la variable "rowScrenn"
;  mov [colScreen],ebx	;carrega el valor de ebx a la variable "colScrenn"
;  call gotoxy			;posicona el cursor a les coodenadres (rowScrenn,colScrenn) de pantalla
;
; Variables utilitzades: 
; rowScreen:	Fila on volem posicionar el cursor a la pantalla.
; colScreen:	Columna on volem posicionar el cursor a la pantall
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
gotoxy proc
   push ebp
   mov  ebp, esp
   Push_all

   ; Quan cridem la funció gotoxy_C(int row_num, int col_num) des d'assemblador 
   ; els paràmetres s'han de passar per la pila
      
   mov eax, [colScreen]
   push eax
   mov eax, [rowScreen]
   push eax
   call gotoxy_C
   pop eax
   pop eax 
   
   Pop_all

   mov esp, ebp
   pop ebp
   ret
gotoxy endp

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; ATENCIÓ: NO PODEU MODIFICAR AQUESTA RUTINA.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Mostrar un caràcter, guardat a la variable carac
; en la pantalla en la posició on està  el cursor,  
; cridant a la funció printChar_C.
;
;Ús de la funció:
;Per fer ús de la funció printch cal guardar el valor ASCII del caràcter que volem imprimer a pantalla
; a la variable "carac" i després fer la crida a la funció
;ex:
;  mov [carac],al	;guarda el valor del registre al a la variable "carac"
;  call printch		;imprimeix el caracter "carac" a la pantalla a la posició actual del cursor	
;
; Variables utilitzades: 
; carac:		Variable on s'emmagatzema el caràcter a imprimir per pantalla
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
printch proc
   push ebp
   mov  ebp, esp

   ;guardem l'estat dels registres del processador perqué
   ;les funcions de C no mantenen l'estat dels registres.
   
   Push_all

   ; Quan cridem la funció  printch_C(char c) des d'assemblador, 
   ; el paràmetre (carac) s'ha de passar per la pila.
 
   xor eax,eax
   mov  al, [carac]
   push eax 
   call printChar_C
 
   pop eax
   Pop_all

   mov esp, ebp
   pop ebp
   ret
printch endp

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; ATENCIÓ: NO  PODEU MODIFICAR AQUESTA RUTINA. 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Llegir un caràcter de teclat   
; cridant a la funció getch_C
; i deixar-lo a la variable tecla.
;
;Ús de la funció:
;Per fer ús de la funció getch cal fer la crida a la funció i després es pot recuperar el valor de
;la tecla pulsada a la variable tecla
;ex:
;  call getch		;captura un caracter de teclat i el guarda a la variable "tecla"
;  mov al,[tecla]	;porta el valor de la variable tecla al registre al
;
; Variables utilitzades: 
; tecla:		Variable on s'emmagatzema el caràcter llegit del teclat
;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
getch proc
   push ebp
   mov  ebp, esp
    
   Push_all

   call getch_C
   mov [tecla],al
 
   Pop_all

   mov esp, ebp
   pop ebp
   ret
getch endp



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Posicionar el cursor a la columna indicada per la variable rowCursor, colCursor
; Per mitja de les formules exposades a continuació es converteixen les coordenades del joc (0-9)
; a coordenades de pantalla de la finestra de joc (rowScreen,colScreen).
; Per posicionar el cursor cal cridar la subrutina gotoxy (que es dona feta).
; Aquesta subrutina posiciona el cursor a la posició indicada per les variables
; rowScreen i colScreen. Aquestes variables s’han de calcular per poder cridar gotoxy.
; Per calcular la posició del cursor a pantalla (rowScreen) i (colScreen)
; cal implementar aquestes fórmules:
;
;            rowScreen=rowScreenIni+(rowCursor*2)
;            colScreen=colScreenIni+(colCursor*4)
;
; Variables utilitzades:
; rowCursor:	Valor numèric de la fila on volem posar el cursor (0-9)
; colCursor:	Valor numèric de la columna on volem posar el cursor (0-9)
; rowScreen:	Fila on volem posicionar el cursor a la pantalla.
; colScreen:	Columna on volem posicionar el cursor a la pantalla.
; rowScreenIni:	Fila de la primera posició de la matriu a la pantalla.
; colScreenIni:	Columna de la primera posició de la matriu a la pantalla.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
showCursor proc
    push ebp
    mov  ebp, esp

    Push_all

    mov ebx, [rowCursor]         ; valor de fila (0–9) traigo al registro ebx al contenido de rowcursor
    mov ecx, [colCursor]         ; valor de columna (0–9) traigo al registro ecx al contenido de colcursor

    mov eax, ebx
    shl eax, 1                   ; multiplicar por 2 si cada fila ocupa 2 líneas
    add eax, [rowScreenIni]      ; sumar offset inicial
    mov [rowScreen], eax        ;muevo el contenido de eax como el contenido de rowscreen para actualizar la variable

    shl ecx, 2                   ; multiplicar por 4 si cada columna ocupa 4 espacios
    add ecx, [colScreenIni]      ; sumar offset inicial
    mov [colScreen], ecx ;muevo el contenido de eax como contenido de rowscreen para actualizar la variable

    push eax                    ; rowScreen
    push ecx                    ; colScreen
    call gotoxy

    Pop_all

    mov esp, ebp
    pop ebp
    ret

showCursor endp



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Aquesta subrutina serveix per a poder accedir a les components de la matriu.
; Calcula l’índex per a accedir a la matriu mBoard en assemblador.
; mBoard[row][col] en C, és [mBoard+pos] en assemblador.
;
;			pos = (row*10 + col ) * TamanyDeDadaEnBytes.
;
; En el nostre cas TamanyDeDadaEnBytes serà 1 perquè mBoard es una matriu de bytes
; i els bytes ocupen una posició de memòria.
; Habitualment les memòries son de 1 byte per dada (8 bits)
;
; Variables utilitzades:
; row:			Valor numèric de la fila on estem realitzant la jugada (0-9)
; col:			Valor numèric de la columna on estem realitzant la jugada (0-9)
; pos:			Índex per a accedir a la matriu mBoard (resultat de calcIndex)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
calcIndex proc
	push ebp
    mov  ebp, esp

    push eax
    push ebx

    mov eax, row         ; eax = row
    mov ebx, row         ; ebx = row

    shl eax, 3           ; eax = row * 8
    shl ebx, 1           ; ebx = row * 2
    add eax, ebx         ; 

    add eax, col         ; eax = row * 10 + col
    mov pos, eax         ; guardar resultado

    pop ebx
    pop eax
    mov esp, ebp
    pop ebp
    ret

calcIndex endp

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Escriu el valor de cada casella, emmagatzemat a mBoard, en la posició corresponent de pantalla.
; Anirem movent el cursor a cada posició del tauler i cridant la funció gotoxy.
; Mostrarem el valor corresponent de la matriu mBoard en pantalla cridant a la subrutina printch
;
; Per a posicionar el cursor a pantalla cal cridar a la subrutina gotoxy (que es dona feta).
; Aquesta subrutina posiciona el cursor a la posició indicada per les rowScreen i colScreen.
; Per calcular la posició del cursor a pantalla (rowScreen) i (colScreen)
; cal utilitzar aquestes fórmules:
;
;            rowScreen=rowScreenIni+(rowCursor*2)
;            colScreen=colScreenIni+(colCursor*4)
;
; Podem accedir al contingut de cada posició de mBoard[row][col] amb la funció calcIndex que
; retorna "pos", que és l'offset que hem d'utilitzar per descarregar de memòria el contingut de la
; matriu [mBorad+pos] (Cal entendre com es posiciona una matriu a memòria!)
;
; Variables utilitzades:
; carac:		Variable on s'emmagatzema el caràcter a imprimir per pantalla
; mBoard:		Matriu de 10x10 enters que conté l'estat del tauler de joc
; pos:			Índex per a accedir a la matriu mBoard (resultat de calcIndex)
; row:			Valor numèric de la fila on estem realitzant la jugada (0-9)
; col:			Valor numèric de la columna on estem realitzant la jugada (0-9)
; rowCursor:	Valor numèric de la fila on volem posar el cursor (0-9)
; colCursor:	Valor numèric de la columna on volem posar el cursor (0-9)
; rowScreen:	Fila on volem posicionar el cursor a la pantalla.
; colScreen:	Columna on volem posicionar el cursor a la pantalla.
; rowScreenIni:	Fila de la primera posició de la matriu a la pantalla.
; colScreenIni:	Columna de la primera posició de la matriu a la pantalla.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

showBoard proc
    push ebp
    mov  ebp, esp
   
     ; Inicialitzar fila (row = 0)
    mov row, 0

next_row:
    cmp row, 10
    jge end_showBoard       ; Si row >= 10, sortir

    ; Inicialitzar columna (col = 0)
    mov col, 0

next_col:
    cmp col, 10
    jge next_row_increment  ; Si col >= 10, passar a la següent fila

    ; Calcular posició a mBoard amb calcIndex(row, col)
    mov eax, row         ; mueve el valor de row a eax
    mov rowCursor, eax   ; luego mueve eax a rowCursor

    mov eax, col         ; mueve el valor de col a eax
    mov colCursor, eax   ; luego mueve eax a colCursor

    call calcIndex          ; retorna pos

    ; Carregar caràcter de mBoard[pos]
    mov eax, pos
    movzx ebx, byte ptr [mBoard + eax]
    mov carac, bl           ; guardar el caràcter

    ; Calcular rowScreen = rowScreenIni + (rowCursor * 2)
    mov eax, rowCursor
    shl eax, 1
    add eax, rowScreenIni
    mov rowScreen, eax

    ; Calcular colScreen = colScreenIni + (colCursor * 4)
    mov eax, colCursor
    shl eax, 2
    add eax, colScreenIni
    mov colScreen, eax

    ; Posicionar cursor i imprimir caràcter
    call gotoxy
    call printch

    ; Incrementar columna
    inc col
    jmp next_col

next_row_increment:
    inc row
    jmp next_row

end_showBoard:
    mov esp, ebp
    pop ebp
    ret
showBoard endp






;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Subrutina que implementa el moviment del cursor a "i" amunt, "k" avall, "j" esquerra, "l" dreta.
; Cridar a la subrutina getch per a llegir una pulsació del teclat a la variable "tecla"
; La rutina accepta les tecles ("i","j","k","l","q","espai") en qualsevol altre cas s'ha de tornar
; a demanar una nova tecla. No sortirem d'aquesta rutina sense una pulsació vàlida.
;	La tecla ‘i’ mou el cursor a amunt, i permet sortir de la rutina.
;	la tecla ‘k’ mou el cursor a avall, i permet sortir de la rutina.
;	la tecla ‘j’ mou el cursor a esquerra, i permet sortir de la rutina.
;	la tecla ‘l’ mou el cursor a dreta, i permet sortir de la rutina.
;	la tecla ‘q’ permet sortir de la rutina.
;	la tecla ‘ ’ permet sortir de la rutina. (i ja es processarà la juagada en un altre rutina).
; S’ha de controlar que la nova posició de rowCursor, colCursor no surti de límits del tauler.
; per exemple: si estem a la casella [0,0] i es polsa la tecla "j" (esquerra) no es pot fer el
; moviment, ja que sortiríem del tauler per l'esquerra, i s’ha de tornar a demanar una pulsació vàlida.
; Si pitgem una tecla no vàlida, s’ha de tornar a esperar a una tecla vàlida.
;
; Variables utilitzades:
; tecla:		Variable on s'emmagatzema el caràcter llegit del teclat
; rowCursor:	Valor numèric de a fila on volem posar el cursor (0-9)
; colCursor:	Valor numèric de a columna on volem posar el cursor (0-9)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
moveCursor proc
   push ebp
   mov  ebp, esp 

   Push_all
 
   call getch

   CMP [tecla], 'i'
   JE Amunt
   CMP [tecla], 'j'
   JE Esquerra
   CMP [tecla], 'k'
   JE Avall
   CMP [tecla], 'l'
   JE Dreta
   JMP fi

Amunt:
   CMP [rowCursor], 0 ;Comprovar si es surt del tauler
   JE fi
   sub [rowCursor], 1
   JMP fi

Esquerra:
   CMP [colCursor], 0 ;Comprovar si es surt del tauler
   JE fi
   sub [colCursor], 1
   JMP fi

Avall:
   CMP [rowCursor], 9 ;Comprovar si es surt del tauler
   JE fi
   add [rowCursor], 1
   JMP fi

Dreta:
   CMP [colCursor], 9 ;Comprovar si es surt del tauler
   JE fi
   add [colCursor], 1

  
fi:
   call showCursor
   Pop_all
   mov esp, ebp
   pop ebp
   ret

moveCursor endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Subrutina que implementa el moviment continu
; S’ha d’anar cridant a la subrutina moveCursor en bucle
; Comprovar que no s'ha seleccionat les tecles ‘ ‘ o 'q'<Quit> (cas en que sortirem de la rutina)
; Si pitgem una tecla no vàlida, s'ha d’esperar a una tecla vàlida.
;
; Variables utilitzades:
; tecla:		Variable on s'emmagatzema el caràcter llegit del teclat
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
moveCursorContinuous proc
	push ebp
	mov  ebp, esp

    Push_all

Bucle:
    call moveCursor
    cmp tecla, 's'
    JE fi
    cmp tecla, ' '
    JE fi
    jmp Bucle
fi:
    Pop_all
    mov esp, ebp
    pop ebp
    ret

moveCursorContinuous endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Presenta el número de jugador(1,2) i la fitxa (X,O) a les caselles corresponents
;
;|     Jugador: 1      Fitxa: X   Neighbours:       |
;
; Convertir el valor int de 32 bits de la variable player a un caràcter ascii 
; i el mostra a la posició indicada per rowScreen i colScreen de la pantalla, [29,15]
; Així mateix, s'ha de mostrar el tipus de fitxa del jugador a la posició de la pantalla, [29,28]
;
; Cal cridar a la subrutina gotoxy per a posicionar el cursor a les coordenades [rowScreen,colScreen]
; i a la subrutina printch per a mostrar el caràcter prèviament guardat a la variable "carac".
;
; Variables utilitzades:
; carac:		Variable on s'emmagatzema el caràcter a imprimir per pantalla
; player:		Variable que indica el jugador al que correspon el torn
; rowScreen:	Fila on volem posicionar el cursor a la pantalla.
; colScreen:	Columna on volem posicionar el cursor a la pantalla.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
showPlayer proc
    push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina
	push_all

	;mov [player], 2
	mov eax, [player]
	add al, '0'       ;'0' es el equivalente de sumar 48 para convertir la variable int en ascii (char)
	mov [carac], al

	mov [rowScreen], 29
	mov [colScreen], 15
	call gotoxy
	call printch

	mov eax, [player]
	cmp eax, 1
	je jugador_1

	mov [carac], 'O'
	jmp fin

	jugador_1:
	mov [carac], 'X'
	jmp fin

	

	fin:
	mov [rowScreen], 29
	mov [colScreen], 28
	call gotoxy
	call printch

	pop_all
 	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

showPlayer endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Aquesta funció suma el nombre de "veïns ocupats" de la posició actual del cursor [rowCursor,colCursor]
; S'ha de sumar el nombre de posicions ocupades al voltant de la posició actual del cursor i guardar
; aquest valor a la variable "neighbors".
; Cal estar alerta, principalment, amb les cel·les del perímetre per no cometre errors d'accés a memòria.
; Una vegada s'ha obtingut el nombre de veïns que té la cel·la s'ha de presentar en pantalla al
; costat de l'etiqueta "Neighbours" [29,44] de la fila de dades de al jugada.
; 
; |     Jugador:       Fitxa:    Neighbours: 8      |    
;
;(Nota: neighbours=8 correspon al cas que totes les posicions al voltant del cursor estan ocupades)
; 
; Aquesta dada es farà servir en la següent tasca per decidir si es pot insertar la fitxa, o no, en
; funció del valor de "neighbors", si val zero no es pot fer la inserció, si és diferenet de zero
; es podrà fer la inserció (això es farà a la rutina putPiece).
; 
; Variables utilitzades:
; carac:		Variable on s'emmagatzema el caràcter a imprimir per pantalla
; mBoard:		Matriu de 10x10 enters que conté l'estat del tauler de joc
; pos:			Índex per a accedir a la matriu mBoard (resultat de calcIndex)
; neighbors:	Indica el nombre de veïns de la casella on està el cursor
; row:			Valor numèric de a fila on estem realitzant la jugada (0-9)
; col:			Valor numèric de a columna on estem realitzant la jugada (0-9)
; rowCursor:	Valor numèric de a fila on volem posar el cursor (0-9)
; colCursor:	Valor numèric de a columna on volem posar el cursor (0-9)
; rowScreen:	Fila on volem posicionar el cursor a la pantalla.
; colScreen:	Columna on volem posicionar el cursor a la pantalla.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CheckAround proc
	push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina
    ; Inicialitzar comptador de veïns
    mov neighbors, 0

    ; Guardar fila i columna actual
    mov eax, rowCursor
    mov row, eax
    mov eax, colCursor
    mov col, eax

    ; Bucle per recórrer les 8 posicions veïnes
    mov esi, -1 ; offset fila
next_row_offset:
    cmp esi, 2
    jge end_checkaround

    mov edi, -1         ; offset columna
next_col_offset:
    cmp edi, 2
    jge next_row_inc

    ; Saltar si és la posició central (0,0)
    cmp esi, 0
    jne check_bounds
    cmp edi, 0
    jne check_bounds
    jmp next_col_inc

check_bounds:
    ; Calcular fila i columna veïna
    mov eax, rowCursor
    add eax, esi
    cmp eax, 0
    jl next_col_inc
    cmp eax, 9
    jg next_col_inc
    mov row, eax

    mov eax, colCursor
    add eax, edi
    cmp eax, 0
    jl next_col_inc
    cmp eax, 9
    jg next_col_inc
    mov col, eax

    ; Calcular posició a mBoard amb calcIndex(row, col)
    call calcIndex      ; retorna pos

    ; Llegir el byte de mBoard[pos] a AL i comprovar si és diferent de 0
    mov eax, pos
    mov al, [mBoard + eax]
    cmp al, ' '
    je next_col_inc

    ; Incrementar comptador de veïns
    inc neighbors

next_col_inc:
    inc edi
    jmp next_col_offset

next_row_inc:
    inc esi
    jmp next_row_offset

end_checkaround:
    ; Convertir valor de neighbors a ASCII
    mov eax, neighbors
    add eax, 48
    mov carac, al

    ; Mostrar a la pantalla a [29,44]
    mov rowScreen, 29
    mov colScreen, 44
    call gotoxy
    call printch

    



 	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

CheckAround endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Situa una fitxa en una posició lliure del tauler de joc si és possible.
; S'ha de crear una rutina on realitzarem la següent seqüència:
;	Mostrar el jugador que té el torn
;	Actualitzar l'estat del tauler de joc
;	Posar la variable "insert" a 0
;	Moviment continu del cursor fins que es polsi "q" o " "
;	Si s'ha polsat "q" sortirem de la rutina
;	Si s'ha polsat " " aleshores avaluarem si la fitxa es pot col·locar a la posició del cursor seleccionada
;		Es podrà col·loca si la casella està lliure (en blanc a mBoard) i té algun veí ocupat (CheckAround).
;		En cas afirmatiu 
;			Col·locar la fitxa del jugador que té el torn
;			Passar el torn a l'altre jugador
;			Posar la variable "insert" a 1 (que usarem en el nivell mig)
;		En cas negatiu no es fa res i es surt de la rutina
;
; La rutina putPiece no és cíclica. Només s'ha d’executar una vegada per col·locar una fitxa i sortir.
; Això és necessari per tal d’aprofitar aquesta rutina en el següent nivell.
; Per tal que es pugui “jugar” de forma repetitiva i, per tant, poder fer proves continues de la rutina
; s’ha implementat la reentrada en el codi C mentre no es polsi la tecla “q” 
;
; Variables utilitzades:
; tecla:		Variable on s'emmagatzema el caràcter llegit del teclat
; player:		Variable que indica el jugador al que correspon el torn
; mBoard:	Matriu de 10x10 enters que conté l'estat del tauler de joc
; pos:		Índex per a accedir a la matriu mBoard (resultat de calcIndex)
; neighbors:	Indica el nombre de veïns de la casella on està el cursor
; row:		Valor numèric de a fila on estem realitzant la jugada (0-9)
; col:		Valor numèric de a columna on estem realitzant la jugada (0-9)
; rowCursor:	Valor numèric de a fila on volem posar el cursor (0-9)
; colCursor:	Valor numèric de a columna on volem posar el cursor (0-9)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
putPiece proc
	push ebp
	mov  ebp, esp
	;Inici codi d'alumne de la rutina
	push_all

	call showBoard
	call showPlayer
	call moveCursorContinuous
	mov [insert], 0

	mov al, [tecla]
	cmp al, 'q'
	je fi

	cmp al, ' '
	jne fi
	
	;calculo posición y compruebo si la casilla esta vacía
	mov eax, [rowCursor]
	mov [row], eax
	mov eax, [colCursor]
	mov [col], eax
	
	call calcIndex
	mov eax, [pos]        
	mov al, [mBoard + eax]         
	
	cmp al, ' '
	jne fi            ; aquí es donde compruebo si esta vacia la casilla

	call CheckAround
	mov ebx, [neighbors]   ;aquí compruebo si hay vecinos (última condición para poder colocar ficha)
	cmp ebx, 0
	je fi

	mov ecx, [player]
	mov dl, 'O'
	cmp ecx, 1
	jne put_piece
	mov dl, 'X'
put_piece:
	mov eax, [rowCursor]
	mov [row], eax
	mov eax, [colCursor]
	mov [col], eax
	call calcIndex ;pongo las 5 lineas de arriba contando esta misma para colocar la ficha en la casilla correcta, sirve para calcular en la posición que estamos y colocar ahi la ficha
	mov eax, [pos]
	mov [mBoard + eax], dl ;coloco la ficha en la casilla donde tengo el cursor

	mov [insert], 1

	mov ebx, [player]
	cmp ebx, 1
	jne set_player_1
	mov [player], 2
	jmp fi
set_player_1:
	mov [player], 1

fi:
	pop_all
 	;Fi codi d'alumne de la rutina
	mov esp, ebp
	pop ebp
	ret

putPiece endp




END
