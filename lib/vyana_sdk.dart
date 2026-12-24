library vyana_sdk;

export 'package:vyana_svara/vyana_svara.dart'
    show
        SvaraAudioFile,
        SvaraDownloadProgressEvent,
        SvaraException,
        SvaraPairing,
        SvaraRecordings,
        SvaraVoiceDestination,
        SvaraVoiceEvent,
        SvaraVoicePhase;

export 'src/ring_manager.dart' show RingManager;
export 'src/ring_models.dart';
export 'src/ring_voice.dart';
export 'src/svara_driver.dart' show kReadingTakenAtKey;
export 'yc_product_plugin.dart';

import 'yc_product_plugin.dart';

/// The PRANA ring API of earlier versions. New code uses `RingManager`.
typedef VyanaSdk = YcProductPlugin;
