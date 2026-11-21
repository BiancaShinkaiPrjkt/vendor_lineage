package com.android.server.wm.sandbox.spoof;

import android.app.AxSandboxManager;
import android.text.TextUtils;

import java.util.List;

public class SettingsSpoofService {
    private static volatile SettingsSpoofService sInstance;

    public static SettingsSpoofService getInstance() {
        return sInstance;
    }

    private final SettingsSpoofRepository mRepository;

    public SettingsSpoofService(SettingsSpoofRepository repository) {
        mRepository = repository;
        sInstance = this;
    }

    public static String getStaticSpoofedValue(String settingName) {
        return AxSandboxManager.getStaticSpoofedValue(settingName);
    }

    public boolean isSpoofSettingEnabled(String packageName, String settingKey, int userId) {
        return mRepository.isSpoofSettingEnabled(packageName, settingKey, userId);
    }

    public void setSpoofSettingEnabled(String packageName, String settingKey, boolean enabled, int userId) {
        mRepository.setSpoofSettingEnabled(packageName, settingKey, enabled, userId);
    }

    public List<String> getEnabledSpoofSettings(String packageName, int userId) {
        return mRepository.getEnabledSpoofSettings(packageName, userId);
    }

    public String getSpoofedSetting(String callingPackage, String settingName, int userId) {
        if (TextUtils.isEmpty(callingPackage) || TextUtils.isEmpty(settingName)) {
            return null;
        }
        if (!mRepository.isSpoofSettingEnabled(callingPackage, settingName, userId)) {
            return null;
        }
        return getStaticSpoofedValue(settingName);
    }
}
