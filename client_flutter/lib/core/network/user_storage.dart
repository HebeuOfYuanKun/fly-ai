import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// 用户信息模型。
class UserProfile {
    final String id;
    final String nickname;
    final String? avatarUrl;
    final String? phone;
    final String? email;
    final int role;
    final int status;

    /// 创建用户信息。
    UserProfile({
        required this.id,
        required this.nickname,
        this.avatarUrl,
        this.phone,
        this.email,
        required this.role,
        required this.status,
    });

    /// 从 JSON 创建用户信息。
    factory UserProfile.fromJson(Map<String, dynamic> json) {
        return UserProfile(
            id: json['id'] as String,
            nickname: json['nickname'] as String,
            avatarUrl: json['avatar_url'] as String?,
            phone: json['phone'] as String?,
            email: json['email'] as String?,
            role: json['role'] as int,
            status: json['status'] as int,
        );
    }

    /// 转换为 JSON。
    Map<String, dynamic> toJson() {
        return {
            'id': id,
            'nickname': nickname,
            'avatar_url': avatarUrl,
            'phone': phone,
            'email': email,
            'role': role,
            'status': status,
        };
    }

    /// 是否为管理员。
    bool get isAdmin => role == 1;

    /// 创建副本。
    UserProfile copyWith({
        String? id,
        String? nickname,
        String? avatarUrl,
        String? phone,
        String? email,
        int? role,
        int? status,
    }) {
        return UserProfile(
            id: id ?? this.id,
            nickname: nickname ?? this.nickname,
            avatarUrl: avatarUrl ?? this.avatarUrl,
            phone: phone ?? this.phone,
            email: email ?? this.email,
            role: role ?? this.role,
            status: status ?? this.status,
        );
    }
}

/// 用户信息持久化存储。
///
/// 使用 [SharedPreferences] 将用户信息持久化到本地，App 重启后无需重新获取。
class UserStorage {
    static const _userKey = 'user_profile';
    final SharedPreferences _prefs;

    /// 创建用户信息存储。
    ///
    /// [prefs] SharedPreferences 实例。
    UserStorage(this._prefs);

    /// 当前用户信息，未设置时为 null。
    UserProfile? get user {
        final jsonStr = _prefs.getString(_userKey);
        if (jsonStr == null) return null;
        try {
            final json = jsonDecode(jsonStr) as Map<String, dynamic>;
            return UserProfile.fromJson(json);
        } catch (e) {
            return null;
        }
    }

    /// 保存用户信息。
    Future<void> setUser(UserProfile user) async {
        final jsonStr = jsonEncode(user.toJson());
        await _prefs.setString(_userKey, jsonStr);
    }

    /// 清除用户信息。
    Future<void> clear() => _prefs.remove(_userKey);
}
