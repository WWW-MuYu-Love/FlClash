package com.follow.clash.service.models

import com.follow.clash.common.AccessControlMode

data class AccessControlProps(
    val enable: Boolean,
    val mode: AccessControlMode,
    val acceptList: List<String>,
    val rejectList: List<String>,
)

data class VpnOptions(
    val enable: Boolean,
    val accessControlProps: AccessControlProps,
    val allowBypass: Boolean,
    val proxyHost: String? = null,
    val proxyPort: Int = 0,
    val bypassDomain: List<String>,
    val tunnel: TunnelNetwork,
    // iOS system tunnel options and the local install loopback; unread here.
    val iosIncludeAllNetworks: Boolean = false,
    val iosExcludeLocalNetworks: Boolean = false,
    val iosExcludeCellularServices: Boolean = false,
    val iosExcludeApns: Boolean = false,
    val iosEnforceRoutes: Boolean = false,
    val iosLoopbackDevice: Boolean = false,
    val iosLoopbackAddress: String = "10.7.0.1",
)
