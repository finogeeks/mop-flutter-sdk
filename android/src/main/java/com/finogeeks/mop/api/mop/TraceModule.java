package com.finogeeks.mop.api.mop;

import android.content.Context;

import com.finogeeks.lib.applet.client.FinAppClient;
import com.finogeeks.lib.applet.client.FinAppProcessClient;
import com.finogeeks.lib.applet.interfaces.FinCallback;
import com.finogeeks.lib.applet.sdk.api.AppletTraceHandler;
import com.finogeeks.lib.applet.sdk.api.IAppletTraceManager;
import com.finogeeks.mop.api.BaseApi;
import com.finogeeks.mop.interfaces.ICallback;
import com.finogeeks.mop.service.MopPluginService;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import io.flutter.plugin.common.MethodChannel;

public class TraceModule extends BaseApi {

    private static final String TAG = "TraceModule";

    public TraceModule(Context context) {
        super(context);
    }

    @Override
    public String[] apis() {
        return new String[]{
                "getAppletTraceLogs",
                "deleteAppletTraceLogFile",
                "deleteAllAppletTraceLogFiles",
                "reportAppletTraceLog",
                "registerTraceAuthorizationHandler"
        };
    }

    @Override
    public void invoke(String event, Map param, ICallback callback) {
        if ("getAppletTraceLogs".equals(event)) {
            handleGetLogs(param, callback);
        } else if ("deleteAppletTraceLogFile".equals(event)) {
            handleDeleteFile(param, callback);
        } else if ("deleteAllAppletTraceLogFiles".equals(event)) {
            handleDeleteAll(param, callback);
        } else if ("reportAppletTraceLog".equals(event)) {
            handleReport(param, callback);
        } else if ("registerTraceAuthorizationHandler".equals(event)) {
            handleRegisterAuth(callback);
        }
    }

    // ==================== 文件管理 ====================

    private void handleGetLogs(Map param, ICallback callback) {
        String apiServer = (String) param.get("apiServer");
        String appId = (String) param.get("appId");

        IAppletTraceManager traceManager = FinAppClient.INSTANCE.getAppletTraceManager();
        traceManager.getAppletTraceLogs(getContext(), apiServer, appId, new FinCallback<List<String>>() {
            @Override
            public void onSuccess(List<String> fileList) {
                Map<String, Object> data = new HashMap<>();
                data.put("list", fileList);
                callback.onSuccess(data);
            }

            @Override
            public void onError(int code, String error) {
                callback.onFail(error);
            }

            @Override
            public void onProgress(int status, String info) {
            }
        });
    }

    private void handleDeleteFile(Map param, ICallback callback) {
        String filePath = (String) param.get("filePath");

        IAppletTraceManager traceManager = FinAppClient.INSTANCE.getAppletTraceManager();
        boolean result = traceManager.deleteAppletTraceLogFile(getContext(), filePath);
        if (result) {
            callback.onSuccess(null);
        } else {
            callback.onFail("delete failed");
        }
    }

    private void handleDeleteAll(Map param, ICallback callback) {
        IAppletTraceManager traceManager = FinAppClient.INSTANCE.getAppletTraceManager();
        traceManager.deleteAllAppletTraceLogFiles(getContext(), new FinCallback<Object>() {
            @Override
            public void onSuccess(Object result) {
                callback.onSuccess(null);
            }

            @Override
            public void onError(int code, String error) {
                callback.onFail(error);
            }

            @Override
            public void onProgress(int status, String info) {
            }
        });
    }

    private void handleReport(Map param, ICallback callback) {
        String apiServer = (String) param.get("apiServer");
        String appId = (String) param.get("appId");
        String filePath = (String) param.get("filePath");

        IAppletTraceManager traceManager = FinAppClient.INSTANCE.getAppletTraceManager();
        traceManager.reportAppletTraceLog(getContext(), apiServer, appId, filePath, new FinCallback<Object>() {
            @Override
            public void onSuccess(Object result) {
                callback.onSuccess(null);
            }

            @Override
            public void onError(int code, String error) {
                callback.onFail(error);
            }

            @Override
            public void onProgress(int status, String info) {
            }
        });
    }

    // ==================== 授权代理 ====================

    private void handleRegisterAuth(ICallback callback) {
        final MethodChannel channel = MopPluginService.getInstance().getMethodChannel();

        FinAppProcessClient.INSTANCE.setAppletTraceHandler(new AppletTraceHandler() {
            @Override
            public void requestUserAuthorization(Context context, String appId,
                                                  AppletTraceHandler.Callback traceCallback) {
                Map<String, Object> params = new HashMap<>();
                params.put("appId", appId);

                HANDLER.post(() -> {
                    channel.invokeMethod("extensionApi:requestTraceAuthorization",
                            params, new MethodChannel.Result() {
                                @Override
                                public void success(Object result) {
                                    if (result instanceof Map) {
                                        Map resultMap = (Map) result;
                                        Object allowed = resultMap.get("allowed");
                                        if (allowed instanceof Boolean && (Boolean) allowed) {
                                            traceCallback.allowAuthorization(true);
                                            return;
                                        }
                                    }
                                    traceCallback.allowAuthorization(false);
                                }

                                @Override
                                public void error(String errorCode, String errorMessage,
                                                  Object errorDetails) {
                                    traceCallback.allowAuthorization(false);
                                }

                                @Override
                                public void notImplemented() {
                                    traceCallback.allowAuthorization(false);
                                }
                            });
                });
            }
        });

        callback.onSuccess(null);
    }
}
