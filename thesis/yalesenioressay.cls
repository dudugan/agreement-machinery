% !TEX encoding = UTF-8 Unicode
%% yalesenioressay.cls
%% A class for Yale College senior essays / theses.
%% Compiles with LuaLaTeX (recommended) or pdfLaTeX.
%% Adapted from axiom.cls (Yale College Journal of Mathematics).
%%
%% Students should NOT need to edit this file. Set your title, name,
%% advisor, department, etc. in main.tex using the commands below.
%%
%%   \title{...}            essay title
%%   \author{...}           your name
%%   \advisor{...}          e.g. \advisor{Professor Jane Doe}
%%   \secondreader{...}     (optional) second reader
%%   \department{...}       e.g. \department{Linguistics}
%%   \degree{...}           default: Bachelor of Arts
%%   \date{...}             submission date printed on title page (default \today)
%%   \submissionyear{...}   year printed on cover/colophon (default: current year)
%%   \email{...}            (optional) used by \maketitle
%%   \essayepigraph{quote}{source}   (optional) epigraph on the colophon page
%%
%% Front-matter commands (used in main.tex):
%%   \makecover      Yale-blue cover page with crest
%%   \makecolophon   colophon / copyright page
%%   \maketitlepage  formal title page
%%
%% Class options:
%%   twoside         two-sided layout for printing (default: oneside)
%%   nolinguistics   do not load styles/linguistics.sty (expex, forest, ...)

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{yalesenioressay}[2026/12/02 v1.0 Yale senior essay class]

\RequirePackage{iftex}

%% ---- Options --------------------------------------------------------------
\newif\if@yse@linguistics \@yse@linguisticstrue
\newcommand\yse@sides{oneside}
\DeclareOption{twoside}{\renewcommand\yse@sides{twoside}}
\DeclareOption{oneside}{\renewcommand\yse@sides{oneside}}
\DeclareOption{nolinguistics}{\@yse@linguisticsfalse}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{memoir}}
\ProcessOptions\relax

\LoadClass[letterpaper, 11pt, \yse@sides]{memoir}

%% ---- Metadata -------------------------------------------------------------
\newcommand\advisor[1]{\gdef\@advisor{#1}}
\newcommand\secondreader[1]{\gdef\@secondreader{#1}}
\newcommand\department[1]{\gdef\@department{#1}}
\newcommand\degree[1]{\gdef\@degree{#1}}
\newcommand\submissionyear[1]{\gdef\@submissionyear{#1}}
\newcommand\email[1]{\gdef\@email{#1}}
\newcommand\essayepigraph[2]{\gdef\@epitextarg{#1}\gdef\@episourcearg{#2}}

\advisor{\textbf{[Set \textbackslash advisor in main.tex]}}
\department{\textbf{[Set \textbackslash department in main.tex]}}
\degree{Bachelor of Arts}
\submissionyear{\the\year}
\let\@secondreader\relax
\let\@email\relax
\let\@epitextarg\relax

%% ---- Packages -------------------------------------------------------------
% Mathematics
\RequirePackage{amsmath}
\RequirePackage{amsfonts}
\RequirePackage{amsthm}
\RequirePackage{amssymb}
\RequirePackage{mathtools}
\RequirePackage{physics}

% Graphic design
\RequirePackage{graphicx}
\RequirePackage[table]{xcolor}
\RequirePackage[pass]{geometry}
\graphicspath{{figures/}{assets/}}

% Typography
\RequirePackage{microtype}
\RequirePackage{anyfontsize}

% TIPA (IPA notation) must be loaded before the Cochineal font package
\if@yse@linguistics
  \RequirePackage[safe]{tipa}
\fi

\ifPDFTeX
    \RequirePackage[utf8]{inputenc}
    \RequirePackage{styles/cochineall}
    \RequirePackage[cochineal,vvarbb]{newtxmath}
    \RequirePackage[cal=boondoxo]{mathalfa}
    \RequirePackage[scale=.92]{AlegreyaSans}
\else
    \RequirePackage{fontspec}
    \setsansfont[Scale=MatchLowercase]{Alegreya Sans}
    \RequirePackage{styles/cochineall}
    \RequirePackage[cochineal,vvarbb]{newtxmath}
    \RequirePackage[cal=boondoxo]{mathalfa}
    \DeclareSymbolFont{operators}{OT1}{Cochineal-TLF}{m}{n}
\fi

% Captions
\RequirePackage{wrapfig}
\RequirePackage[font=sf, labelfont=bf]{caption}

% Misc
\RequirePackage{siunitx}
\RequirePackage{hyperref}
\RequirePackage{csquotes}
\RequirePackage{titling}
\RequirePackage{hologo}
\RequirePackage{epigraph}
\RequirePackage[en-GB]{datetime2}
\DTMlangsetup{ord=omit}

% Epigraph styling
\RequirePackage{etoolbox}
\newlength\epitextskip
\pretocmd{\@epitext}{\em}{}{}
\apptocmd{\@epitext}{\em}{}{}
\patchcmd{\epigraph}{\@epitext{#1}\\}{\@epitext{#1}\\[\epitextskip]}{}{}
\setlength\epigraphrule{0pt}
\setlength\epitextskip{2ex}

% Colors
\definecolor{yale-blue}{cmyk}{1,.75,.08,.40}
\definecolor{darkblue}{rgb}{0, 0, 0.5}
\hypersetup{
    colorlinks=true,
    citecolor=yale-blue,
    linkcolor=yale-blue,
    urlcolor=yale-blue
}

% Tables
\RequirePackage{booktabs}
\RequirePackage{tabularx}
\RequirePackage{multirow}
\newcolumntype{Y}{>{\centering\arraybackslash}X}

% Linguistics (examples, glosses, trees)
\if@yse@linguistics
  \RequirePackage{styles/linguistics}
\else
  \RequirePackage{enumitem}
\fi

% Running heads
\renewcommand*{\memUChead}[1]{\itshape #1}

% Bibliography (Semantics & Pragmatics unified style, author-year)
\RequirePackage[
    bibstyle=bibliography/biblatex-sp-unified,
    citestyle=bibliography/sp-authoryear-comp,
    maxcitenames=3,
    maxbibnames=99,
    backend=biber,
]{biblatex}

\DeclareSourcemap{
  \maps[datatype=bibtex]{
    \map{
       \step[fieldsource=url, notmatch=\regexp{wiki}, final=1]
       \step[fieldset=urldate, null]
    }
  }
}
\AtEveryBibitem{\clearfield{note}}
\renewbibmacro*{doi+eprint+url}{%
    \printfield{doi}%
    \newunit\newblock%
    \iftoggle{bbx:eprint}{\usebibmacro{eprint}}{}%
    \newunit\newblock%
    \iffieldundef{doi}{\usebibmacro{url+urldate}}{}%
}

\RequirePackage{cleveref}

%% ---- \maketitle (simple, article-style title block) -----------------------
\def\@maketitle{%
  \newpage
  \null
  \begin{center}%
  \let \footnote \thanks
    {\LARGE \@title \par}%
    \vskip 1.5em%
    {\large
      \lineskip .5em%
      \begin{tabular}[t]{c}%
        \@author
      \end{tabular}\par}%
    \ifx\@email\relax\else
      \vskip 1em%
      {\large \href{mailto:\@email}{\nolinkurl{\@email}}}%
    \fi
  \end{center}%
  \par
  \vskip 1.5em}

%% ---- Cover page -----------------------------------------------------------
\newcommand\makecover{%
  \begin{titlingpage}
  \pagecolor{yale-blue}%
  \noindent
  \makebox[0pt][l]{%
    \raisebox{-\totalheight}[0pt][0pt]{%
      \includegraphics[width=\paperwidth, draft=false]{assets/yale-crest.pdf}}}%
  \vspace{.1cm}%
  \color{white}%
  \begingroup\Large
  \noindent
  \kern-.1em\@author, \@submissionyear \par
  \noindent
  Department of \@department, Yale University
  \endgroup
  \vfill
  \begin{center}
  \parbox{9.5cm}{\centering\Huge\scshape\sffamily\MakeLowercase{\@title}}
  \end{center}
  \vfill
  \clearpage        % ship the cover while the page is still blue...
  \nopagecolor      % ...then reset, so a twoside blank verso stays white
  \pagecolor{white}%
  \end{titlingpage}
}

%% ---- Colophon -------------------------------------------------------------
\newcommand\makecolophon{%
  \clearpage\thispagestyle{empty}\null
  \ifx\@epitextarg\relax\else
    \epigraph{\itshape\@epitextarg}{--- \@episourcearg}%
  \fi
  \vfill
  \noindent
  \parbox{8cm}{%
    This document was typeset with
    \ifPDFTeX\hologo{pdfLaTeX}\else\ifLuaTeX\hologo{LuaLaTeX}\else\hologo{XeLaTeX}\fi\fi.
    Serif text is set in Cochineal. Sans-serif text is set in Alegreya Sans.\\[2ex]
    \parbox{5.7cm}{\emph{\@title}}\\[2ex]
    \copyright\ \@author\ \@submissionyear. All rights reserved.
  }%
  \clearpage
}

%% ---- Formal title page ----------------------------------------------------
\newcommand\maketitlepage{%
  \clearpage
  \begin{titlingpage}
  \null
  \begin{center}%
  \parbox{9.8cm}{\centering\LARGE \@title \par}%
  \vskip 7ex%
  {\large \@author}\par
  \vskip 1ex
  {\large Advised by \@advisor}\par
  \ifx\@secondreader\relax\else
    \vskip 1ex
    {\large Second reader: \@secondreader}\par
  \fi
  \end{center}%
  \vfill
  \begin{center} \itshape
  \parbox{8.3cm}{\centering
  Submitted to the faculty of the Department of \@department \\
  in partial fulfillment of the requirements for the degree of \\
  \@degree}
  \end{center}
  \vspace{2ex}
  \begin{center}
      Yale University \\
      \@date
  \end{center}
  \par
  \vskip 1.5em
  \end{titlingpage}
}

%% ---- Contents and lists start on a new page ------------------------------
%% (memoir's versions do not clear the page by themselves)
\let\yse@tableofcontents\tableofcontents
\let\yse@listoffigures\listoffigures
\let\yse@listoftables\listoftables
\renewcommand*\tableofcontents{\clearforchapter\yse@tableofcontents}
\renewcommand*\listoffigures{\clearforchapter\yse@listoffigures}
\renewcommand*\listoftables{\clearforchapter\yse@listoftables}

\endinput
