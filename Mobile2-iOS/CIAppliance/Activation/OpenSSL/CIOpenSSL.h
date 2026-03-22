//
//  CIOpenSSL.h
//

@import Foundation;
@import Security;


@interface CIOpenSSL : NSObject

+ (NSString*) CSRPEMWithKeyPublicKeyData:(CFDataRef)publicKeyData
						  privateKeyData:(CFDataRef)privateKeyData;

+ (NSData*) certificateDERFromPEM:(NSString*)certificatePEM;

@end
