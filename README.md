# Rastreio Entregas — Flutter MVP

Aplicativo demonstrativo de rastreamento de pedidos com mapa, rota desenhada, marcador do entregador, destino, status e estimativa de chegada.

## Executar

1. Instale Flutter SDK e configure Android Studio ou Xcode.
2. Na raiz do projeto, execute:

```bash
flutter pub get
flutter run
```

## O que já está incluído

- Tela de acompanhamento com mapa OpenStreetMap.
- Linha de rota e marcadores de entregador/destino (dados fictícios).
- Cartão do pedido e status.
- Cálculo de ETA didático baseado em distância em linha reta e velocidade média configurada.

**Importante:** a estimativa exibida é apenas demonstrativa. Não é uma previsão real de navegação, pois não considera ruas, trânsito, semáforos ou desvios.

## Arquitetura sugerida

```text
lib/
  core/
    config/             # ambiente, URLs e chaves
    errors/             # erros padronizados
    network/            # Dio, interceptors, autenticação
  features/
    tracking/
      domain/
        entities/       # Delivery, CourierPosition
        repositories/   # contratos
        usecases/       # ObserveTracking, CalculateEta
      data/
        datasources/    # REST e WebSocket
        models/         # DTOs/serialização
        repositories/   # implementações
      presentation/
        pages/          # tela de rastreio
        widgets/        # mapa, ETA, status
        providers/      # estado Riverpod
```

O código atual é um **MVP visual inicial**. Os arquivos `domain/delivery.dart` e `data/eta_calculator.dart` são pontos de partida para extrair entidades e casos de uso completos.

## Próximos passos para produção

1. **Backend:** API REST para pedidos e autenticação; WebSocket para eventos de rastreio.
2. **Aplicativo do entregador:** publicar coordenadas autorizadas a cada intervalo ou deslocamento adequado, com controles de privacidade e consumo de bateria.
3. **Rota e ETA reais:** integrar um provedor de rotas/trânsito (por exemplo, Google Maps Platform ou Mapbox) no backend ou por meio de um serviço seguro. Não calcular ETA de produção apenas pela distância em linha reta.
4. **Segurança:** autorizar cada cliente a consultar somente seus pedidos; validar entregador, pedido e permissões no servidor; usar TLS e tokens de curta duração.
5. **Privacidade:** coletar localização somente durante a entrega e informar claramente ao entregador e ao cliente como ela é usada.
6. **Mapas:** OpenStreetMap é adequado para protótipo, mas os tiles públicos têm política de uso e não devem ser tratados como infraestrutura gratuita ilimitada de produção. Avalie um provedor contratado ou hospede uma solução própria.
7. **Qualidade:** testes unitários de ETA/status, testes de integração de reconexão WebSocket, telemetria e tratamento de GPS indisponível.

## Pacotes escolhidos

- `flutter_map` + `latlong2`: renderização do mapa e coordenadas.
- `geolocator`: permissões e stream de localização do dispositivo.
- `flutter_riverpod`: gerenciamento de estado e injeção de dependências.
- `dio`: HTTP e interceptors.
- `socket_io_client`: comunicação em tempo real caso o backend use Socket.IO.
- `go_router`: navegação e deep links.

Confirme as versões compatíveis com seu Flutter SDK e consulte a documentação oficial dos pacotes antes de publicar.
