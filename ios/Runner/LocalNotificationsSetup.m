#import "LocalNotificationsSetup.h"

#import "GeneratedPluginRegistrant.h"
#import <Flutter/Flutter.h>
#import <flutter_local_notifications/FlutterLocalNotificationsPlugin.h>

static void registerPlugins(NSObject<FlutterPluginRegistry> *registry) {
  [GeneratedPluginRegistrant registerWithRegistry:registry];
}

void VCareConfigureLocalNotificationPluginRegistrant(void) {
  [FlutterLocalNotificationsPlugin setPluginRegistrantCallback:registerPlugins];
}