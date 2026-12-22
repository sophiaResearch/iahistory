# Este archivo contiene todos los estilos globales
# para las imagenes/diagramas hecho en latex

latex_tkz_style = r"""

\tikzset{
    % Estilo red neuronal
    nodo red_neuronal/.style={
        rectangle,
        rounded corners,
        draw=colorEjes,
        color=colorTexto,
        very thick
    },
    % Estilo Capa 
    nodo capa/.style={
        rectangle,
        rounded corners,
        draw=colorPrimario, % Color del borde
        fill=colorPrimario, % Color del relleno (fondo)
        text=colorFondo,    % Color de la letra
        very thick
    },
    nodo circuloMorado/.style={
        circle,
        draw=colorPrimario,
        fill=colorPrimario,
        text=colorFondo
    },
    nodo circuloRojo/.style={
        circle,
        draw=colorSalida,
        fill=colorSalida,
        text=colorFondo
    },
    nodo circuloAzul/.style={
        circle,
        draw=colorEntrada,
        fill=colorEntrada,
        text=colorEntrada
    },
    % Flecha estándar compatible con modo claro/oscuro
    flecha/.style={
        ->,
        line width=1.6pt,
        color=colorTexto
    },
    % Etiqueta de arista (pesos / activación)
    etiqueta arista/.style={
        midway,
        font=\small,
        color=colorTexto,
        inner sep=2pt
    }
}

"""
