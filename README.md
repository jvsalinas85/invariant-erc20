# AdvancedToken - Tests de Invariantes con Foundry

Este proyecto utiliza **Foundry** para probar la robustez del contrato ERC20 `AdvancedToken` mediante **tests de invariantes**.

## ¿Qué es un test de invariante?

Un test de invariante no prueba un caso específico, sino que verifica que ciertas "leyes físicas" del sistema **siempre** se cumplan, sin importar el orden ni la combinación de llamadas a las funciones del contrato. Foundry genera secuencias aleatorias de llamadas y, tras cada una, valida que las invariantes se mantengan.

## Objetivo de los tests invariantes en este proyecto

El objetivo es asegurar que el contrato `AdvancedToken` nunca viole las siguientes propiedades fundamentales:

1. **El suministro total (`totalSupply`) siempre es consistente**  
   El suministro total debe coincidir con el valor teórico calculado como:  
   `totalMinted - totalBurned`

2. **El suministro total nunca supera el máximo permitido (`MAX_SUPPLY`)**  
   No importa cuántas veces se intente mintear, el contrato nunca debe permitir que el suministro total exceda el límite.

## ¿Cómo funcionan los tests?

- Se crea un contrato especial llamado `Handler` que expone funciones como `mint`, `burn` y `transfer` para ser llamadas aleatoriamente.
- Se agregan varios usuarios simulados.
- Foundry ejecuta miles de combinaciones aleatorias de llamadas a estas funciones.
- Después de cada secuencia, se verifica que las invariantes se mantengan.

## ¿Por qué es útil?

- Detecta errores que podrían pasar desapercibidos en tests unitarios tradicionales.
- Garantiza que el contrato es seguro y robusto ante cualquier secuencia de uso.

## ¿Cómo correr los tests?

```shell
forge test --match-path tests/AdvancedToken.invariant.t.sol
```

---

**En resumen:**  
Los tests de invariantes te ayudan a dormir tranquilo: si pasan, sabes que tu contrato mantiene sus reglas fundamentales bajo cualquier circunstancia.
