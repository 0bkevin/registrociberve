# Revisión independiente de contexto y fuentes externas

**Objeto:** `docs/informes/informe-ciberseguridad-venezuela-2026.json`.

**Corte:** 14 de octubre de 2026. Revisión de cifras, métodos, transferibilidad y referencias APA de CONATEL, Banesco, GEM/IESA, PNUD, ITU y fuentes internacionales/científicas. No se modificó el borrador ni la aplicación.

## Dictamen

**No se detectaron errores materiales que impidan entregar las secciones revisadas.** La tesis se presenta como inferencia condicionada y se conservan los límites de observación. Se incorporaron adecuadamente las objeciones anteriores: TEA decreciente, EBO distinto de supervivencia, operaciones bancarias distintas de pagos, apertura como contexto y muestras científicas distintas de población venezolana.

## Comprobaciones

| Bloque del JSON | Elemento | Resultado |
| --- | --- | --- |
| 5 y 50 | CONATEL: 24.929.532 frente a 22.894.115 usuarios; 4.140.291 frente a 3.623.553 suscripciones residenciales | Correcto. El incremento de 8,89% coincide con el informe. Se indica carácter preliminar y diferencia de unidades. |
| 51 | Banesco: más de 2.300 millones de operaciones, 10,71% interanual y 468 millones en Pago Móvil | Correcto como cifras declaradas. Consultas y gestión están expresamente separadas de la interpretación de todos los eventos como pagos. No se extrapola a toda la banca ni se certifica eficacia de controles. |
| 5, 52 y tabla 7 | PNUD: apertura externa gradual y reformas proparticipación privada | Correcto. La fuente del 11 de agosto de 2026 sustenta el contexto; el borrador no convierte proyecciones anuales en resultados ni atribuye ataques a reformas. |
| 5 y 53 | TEA 22,7% / 11,7% / 7,7%; 34 startups de Demo Days; EBO inferior al 2% | Correcto. No se infiere auge universal ni 98,1% de fracaso. La edad 18–64 y etapas de TEA están bien descritas. |
| 57–58 | ITU GCI 2024, cinco pilares y 40,42/100 | **Verificado visualmente** en p. 69 impresa, página 78 del PDF: legal 15,01; técnico 4,56; organizacional 12,23; capacidades 4,69; cooperación 3,93. Suma 40,42 y nivel T4 Evolving. Correctos el rezago temporal y la interpretación como compromisos/capacidades documentadas. |
| 72 | NCSC, previsión 2025 hasta 2027 | Correcto. Se identifica como evaluación prospectiva y se evita cuantificación venezolana o atribución de IA a los casos del registro. |
| 73 | Declaración Five Eyes del NCSC | Confirmados título y fecha **22 de junio de 2026**. Acciones de identidad, parches, reducción de superficie y recuperación coinciden con el texto; reconoce beneficios defensivos. |
| 74 | Heiding et al. 2026, N=101, 54% IA/expertos frente a 12% control | Correcto. Se distingue clic experimental de compromiso y de una tasa venezolana. La publicación es de 2026 y los experimentos usan modelos anteriores; el borrador no promete eficacia actual idéntica. |
| 74 | Cau et al. 2025, prepublicación v2, N=750 | Confirmados autores, N y revisión del **15 de diciembre de 2025**. El resumen respalda comparación con explicaciones expertas y variaciones por modelo/estilo. El carácter de prepublicación se mantiene. |
| 75 | Spracklen et al. 2025: 16 modelos y 576.000 muestras; Bappy et al. 2026: 15 ingenieros | Correctos. El riesgo de paquetes inexistentes se expresa como oportunidad potencial; el estudio cualitativo no se convierte en tasa universal. |
| 77 | DBIR: 31.861 incidentes, 22.625 brechas, 145 países y ventana noviembre 2024–octubre 2025 | Coincide con la tabla de industrias y ventana principal. Se reconocen muestra de conveniencia y denominadores variables. |
| 77 | ENISA: 8.257 incidentes de 2025 | Correcto. No se calcula crecimiento a partir de la edición anterior, que cambió ventana y cobertura. |
| 77 | WEF: 804 participantes calificados de 92 países | Correcto; se identifica como percepciones, sin convertir respuestas en incidencia técnica nacional. |
| 79–80 y escenarios | Validación parcial y condicional de la tesis | Correcta separación entre frecuencia, gravedad, sofisticación y visibilidad. Los escenarios se presentan sin probabilidades calculadas. |

## Referencias APA 7

Las referencias del ámbito revisado contienen autores, fechas, títulos, fuentes editoriales y URLs o DOI identificables. Los artículos incluyen el volumen y número de artículo, o páginas y editor de las actas. GEM incluye recuperación por ser un perfil actualizable. Los sufijos IESA `s. f.-a` y `s. f.-b` corresponden a los títulos ordenados alfabéticamente: *Gestión…* antes de *IESA y UCAB…*. La fecha institucional de PNUD y las dos publicaciones NCSC son coherentes con las páginas originales.

Sugerencia editorial menor: para documentos largos que contienen tablas o apartados concretos, se pueden añadir localizadores de página a las citas de CONATEL, Banesco y DBIR. APA no los exige al parafrasear; su incorporación facilitaría auditar los números. ITU ya identifica la página en la nota de la tabla.

Sugerencia menor de precisión: al describir Cau, «resultados estadísticamente comparables» reproduce la conclusión del resumen y es aceptable; si se desea máxima prudencia inferencial, «resultados compatibles con una protección comparable en ese experimento» evita que se interprete como equivalencia universal demostrada.

## Fuentes nuevamente contrastadas durante esta ronda

- [GCI 2024, fuente ITU](https://www.itu.int/en/ITU-D/Cybersecurity/Documents/GCIv5/2401416_1b_Global-Cybersecurity-Index-E.pdf), p. 69: se renderizó y leyó la ficha completa de Venezuela.
- [Cau et al., arXiv 2507.07916](https://arxiv.org/abs/2507.07916): ficha y resumen de la versión 2.
- [NCSC, The AI shift in cyber risk: Why leaders must act now](https://www.ncsc.gov.uk/news/the-ai-shift-in-cyber-risk-why-leaders-must-act-now): declaración conjunta y fecha.

El resto se cotejó con las fuentes primarias y notas ya verificadas de `docs/research/contexto-externo.md`. La revisión no certifica las secciones legales, el inventario del registro ni la atribución de incidentes, que corresponden a otros ámbitos de revisión.
