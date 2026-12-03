Pod::Spec.new do |s|

    s.name                      = 'TeadsEquativAdapter'
    s.version                   = '6.3.0'
    s.summary                   = "Equativ Display SDK 8 Adapter for Teads' iOS SDK"
    s.module_name               = 'TeadsEquativAdapter'
    s.description               = <<-DESC
                                Use this adapter to include Teads as a demand source in your Equativ Display SDK 8 mediation waterfall.
                                Supersedes TeadsSASAdapter, which targets the deprecated Smart Display SDK 7.
                                DESC
    s.homepage                  = 'https://github.com/teads/TeadsSDK-iOS'
    s.documentation_url         = 'https://sdk.teads.com/docs/ios/Mediation/equativ'
    s.license                   = { :type => 'Copyright', :text => 'Copyright Teads 2026' }
    s.authors                   = { 'Teads' => 'support-sdk@teads.tv'}

    s.source                    = { :git => 'https://github.com/teads/TeadsSDK-iOS.git', :tag => "#{s.version}"}
    s.platform                  = 'ios'
    s.ios.deployment_target     = '14.0'
    s.swift_version             = '5.0'
    s.static_framework          = true
    s.requires_arc              = true
    s.user_target_xcconfig      = { 'OTHER_LDFLAGS' => '-ObjC' }
    s.source_files              = ['MediationAdapters/TeadsEquativAdapter/**/*{.swift}', 'MediationAdapters/Common/*{.swift}']

    s.dependency                'TeadsSDK', s.version.to_s
    s.dependency                'Equativ-Display-SDK', '~> 8.6'

end
