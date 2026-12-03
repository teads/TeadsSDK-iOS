Pod::Spec.new do |s|

    s.name                      = 'TeadsSASAdapter'
    s.version                   = '6.3.0'
    s.summary                   = "[DEPRECATED] Smart Display SDK 7 Adapter for Teads' iOS SDK - use TeadsEquativAdapter"
    s.module_name               = 'TeadsSASAdapter'
    s.deprecated                = true
    s.description               = <<-DESC
                                DEPRECATED - no further updates, critical fixes only at Teads' discretion.
                                This adapter targets Smart Display SDK 7, the previous generation of
                                Equativ's mediation SDK. Migrate to TeadsEquativAdapter, which targets
                                Equativ Display SDK 8. The two pods cannot be installed in the same
                                target: both Equativ SDK generations vendor a framework named SASDisplayKit.
                                DESC
    s.homepage                  = 'https://github.com/teads/TeadsSDK-iOS'
    s.documentation_url         = 'https://sdk.teads.com/docs/ios/Mediation/smart'
    s.license                   = { :type => 'Copyright', :text => 'Copyright Teads 2026' }
    s.authors                   = { 'Teads' => 'support-sdk@teads.tv'}

    s.source                    = { :git => 'https://github.com/teads/TeadsSDK-iOS.git', :tag => "#{s.version}"}
    s.platform                  = 'ios'
    s.ios.deployment_target     = '14.0'
    s.swift_version             = '5.0'
    s.static_framework          = true
    s.requires_arc              = true
    s.source_files              = ['MediationAdapters/TeadsSASAdapter/**/*{.swift}', 'MediationAdapters/Common/*{.swift}']
    s.swift_versions            = ['4.3', '5.0', '5.1']

    s.dependency                'TeadsSDK', s.version.to_s
    s.dependency                'Smart-Display-SDK', '>= 7.6.2'

end
