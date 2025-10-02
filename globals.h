#pragma once


//Matriu 10x10 que conté l'estat del tauler de 5inaRow   0   1   2   3   4   5   6   7   8   9
extern "C" char mBoard[10][10] = {				 /*0*/ {' ',' ',' ',' ',' ',' ',' ',' ',' ',' '},
/*1*/ {' ',' ',' ',' ',' ',' ',' ',' ',' ',' '},
/*2*/ {' ',' ',' ',' ',' ',' ',' ',' ',' ',' '},
/*3*/ {' ',' ',' ',' ',' ',' ',' ',' ',' ',' '},
/*4*/ {' ',' ',' ',' ','X','O',' ',' ',' ',' '},
/*5*/ {' ',' ',' ',' ','O','X',' ',' ',' ',' '},
/*6*/ {' ',' ',' ',' ',' ',' ',' ',' ',' ',' '},
/*7*/ {' ',' ',' ',' ',' ',' ',' ',' ',' ',' '},
/*8*/ {' ',' ',' ',' ',' ',' ',' ',' ',' ',' '},
/*9*/ {' ',' ',' ',' ',' ',' ',' ',' ',' ',' '} };


extern "C" char tecla;			// Variable on s'emmagatzema el caràcter llegit del teclat

extern "C" int row;				//Valor numèric de a fila on estem realitzant la jugada (0-9)
extern "C" int col;				//Valor numèric de a columna on estem realitzant la jugada (0-9)

extern "C" int colCursor;		//Valor numèric de a columna on volem posar el cursor (0-9)
extern "C" int rowCursor;		//Valor numèric de a fila on volem posar el cursor (0-9)

extern "C" int player;			//Variable que indica el jugador al que correspon el torn

extern "C" int rowScreen;		//Fila on volem posicionar el cursor a la pantalla
extern "C" int colScreen;		//Columna on volem posicionar el cursor a la pantalla

extern "C" int rowScreenIni;	//Fila de la primera posició de la matriu a la pantalla
extern "C" int colScreenIni;	//Columna de la primera posició de la matriu a la pantalla


extern "C" int pos;				//Índex per a accedir a la matriu mBoard (resultat de calcIndex)
extern "C" char carac;			//Variable on s'emmagatzema el caràcter a imprimir per pantalla

extern "C" int neighbors;		//Indica el nombre de veïns de la casella on està el cursor
extern "C" int insert;			//0:Encara no hi ha guanyador, 1:guanya player 1, 2:guanya player 2, 3: empat
