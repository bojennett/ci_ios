
#import "CIOpenSSL.h"

#include <openssl/ssl.h>
#include <openssl/rsa.h>
#include <openssl/pem.h>


@interface CIOpenSSL (Private)

+ (NSString*) truncateCSRPEM:(NSString*)csr;
+ (NSString*) restoreCertificatePEM:(NSString*)certificate;

+ (RSA*) createRSAWithPublicKeyData:(CFDataRef)publicKeyData privateKeyData:(CFDataRef)privateKeyData;

@end


@implementation CIOpenSSL

+ (NSString*) CSRPEMWithKeyPublicKeyData:(CFDataRef)publicKeyData
						  privateKeyData:(CFDataRef)privateKeyData
{
	/*
	 Certificate signing request is a message sent from an applicant to a certificate authority, which usually includes:
	 
	 Country Name (2 letter code) [US]
	 State or Province Name (full name) [BC]
	 Locality Name (e.g., city) [Vancouver]
	 Organization Name (e.g., company) [My Company Ltd]
	 Organizational Unit Name (e.g., section)
	 Common Name (e.g., your name or your server’s hostname)
	 Email Address

	 Implementation Steps:
	 
	 Convert keys data from Apple's PKCS#1 to OpenSSL internal format
	 Set version
	 Set subject
	 Set public key
	 Set sign key
	 Free
	 */
//	NSString* keyyy;
	int             ret = 0;
	RSA             *r = NULL;
//	BIGNUM          *bne = NULL;
 
	int             nVersion = 1;
//	int             bits = 2048;
//	unsigned long   e = RSA_F4;
 
	X509_REQ        *x509_req = NULL;
	X509_NAME       *x509_name = NULL;
	EVP_PKEY        *pKey = NULL;
	BIO             *bio = NULL;
 
//	const char      *szCountry = "CA";
//	const char      *szProvince = "BC";
//	const char      *szCity = "Vancouver";
//	const char      *szOrganization = "Dynamsoft";
	NSString		*szCommon = [NSUUID UUID].UUIDString;
 
	size_t length = 0;
	void* data = NULL;
	
	NSString* result;
	
//	// 1. generate rsa key
//	bne = BN_new();
//	ret = BN_set_word(bne,e);
//	if(ret != 1){
//		goto free_all;
//	}
// 
//	r = RSA_new();
//	ret = RSA_generate_key_ex(r, bits, bne, NULL);
//	if(ret != 1){
//		goto free_all;
//	}
	
	// 1. Convert SecKeyRef to c-string, then convert it to RSA format
	
	r = [self createRSAWithPublicKeyData:publicKeyData privateKeyData:privateKeyData];
 
	// 2. set version of x509 req
	x509_req = X509_REQ_new();
	ret = X509_REQ_set_version(x509_req, nVersion);
	if (ret != 1){
		goto free_all;
	}
 
	// 3. set subject of x509 req
	x509_name = X509_REQ_get_subject_name(x509_req);
 
//	ret = X509_NAME_add_entry_by_txt(x509_name,"C", MBSTRING_ASC, (const unsigned char*)szCountry, -1, -1, 0);
//	if (ret != 1){
//		goto free_all;
//	}
// 
//	ret = X509_NAME_add_entry_by_txt(x509_name,"ST", MBSTRING_ASC, (const unsigned char*)szProvince, -1, -1, 0);
//	if (ret != 1){
//		goto free_all;
//	}
// 
//	ret = X509_NAME_add_entry_by_txt(x509_name,"L", MBSTRING_ASC, (const unsigned char*)szCity, -1, -1, 0);
//	if (ret != 1){
//		goto free_all;
//	}
// 
//	ret = X509_NAME_add_entry_by_txt(x509_name,"O", MBSTRING_ASC, (const unsigned char*)szOrganization, -1, -1, 0);
//	if (ret != 1){
//		goto free_all;
//	}
// 
	ret = X509_NAME_add_entry_by_txt(x509_name,"CN", MBSTRING_ASC, (const unsigned char*)szCommon.UTF8String, -1, -1, 0);
	if (ret != 1){
		goto free_all;
	}
 
	// 4. set public key of x509 req
	pKey = EVP_PKEY_new();
	EVP_PKEY_assign_RSA(pKey, r);
	r = NULL;   // will be free rsa when EVP_PKEY_free(pKey)
 
	ret = X509_REQ_set_pubkey(x509_req, pKey);
	if (ret != 1){
		goto free_all;
	}
 
	// 5. set sign key of x509 req
	ret = X509_REQ_sign(x509_req, pKey, EVP_sha256());    // return x509_req->signature->length
	if (ret <= 0){
		goto free_all;
	}
 /*
  BIO* pBio = BIO_new(BIO_s_mem());
  BIO_write(pBio, pData, nSize); //pData points to PEM encoded
  Certificate Request, with 						 //
  size as nSize.
  X509_REQ* pX509_Req = PEM_read_bio_X509_REQ(pBio, 0, 0, 0);
  
  for opposite functionality take look at PEM_write_bio_X509_REQ()....
  */
	bio = BIO_new(BIO_s_mem());
	ret = PEM_write_bio_X509_REQ(bio, x509_req);
	if(ret != 1)
		goto free_all;
	
	length = BIO_ctrl_pending(bio);
	data = malloc(length);
	ret = BIO_read(bio, data, length);

	if(ret > 0) {
		length = ret;
		result = [NSString stringWithCString:(const char*)data encoding:NSASCIIStringEncoding];
	}
	else {
		result = nil;
	}

	free(data);

	// 6. free
free_all:
	X509_REQ_free(x509_req);
	BIO_free_all(bio);
 
	EVP_PKEY_free(pKey);
//	BN_free(bne);
 
	result = [self truncateCSRPEM:result];
	
	return result;
}

+ (NSData*) certificateDERFromPEM:(NSString*)certificatePEM
{
	/*
	 Check the certificate validity and restore it if necessary
	 */
	certificatePEM = [self restoreCertificatePEM:certificatePEM];
	NSData* pem = [certificatePEM dataUsingEncoding:NSASCIIStringEncoding allowLossyConversion:NO];
	
	NSData* certificateDER = nil;
	
	BIO* bio = BIO_new(BIO_s_mem());
	BIO_write(bio, pem.bytes, pem.length);
	X509* X509 = PEM_read_bio_X509(bio, NULL, NULL, NULL);//X509_REQ(pBio, 0, 0, 0);

	if(X509)
	{
		unsigned char* outData = NULL;
		int encodedLength = i2d_X509(X509, &outData);
		if(encodedLength > 0)
			certificateDER = [NSData dataWithBytesNoCopy:outData length:encodedLength];
	}
	
	return certificateDER;
}

@end


/*
 Both CSR truncation and Certs restoration are needed because back-end wrong-formatting the items. Remove this extension when back-end start handling CSR and Certificates of proper (X.509 PEM) format, including header-footer armoring and LFs
 */
@implementation CIOpenSSL (Private)

+ (NSString*) truncateCSRPEM:(NSString*)csr
{
	/*
	 Remove the header
	 */
	csr = [csr stringByReplacingOccurrencesOfString:@"-----BEGIN CERTIFICATE REQUEST-----\n" withString:@""];
	
	/*
	 Remove the footer and (optional) signature
	 */
	NSRange range = [csr rangeOfString:@"\n-----END CERTIFICATE REQUEST"];
	if(range.location != NSNotFound)
		csr = [csr substringToIndex:range.location];
	
	return csr;
}

+ (NSString*) restoreCertificatePEM:(NSString*)certificate
{
//	return @"-----BEGIN CERTIFICATE-----\nMIID4TCCAckCBACkJmgwDQYJKoZIhvcNAQELBQAwOTELMAkGA1UEBhMCVVMxEzAR\nBgNVBAgTCkNhbGlmb3JuaWExFTATBgNVBAoTDE9yZ2FuaXphdGlvbjAgFw0xNjAx\nMDkxNjAyMzRaGA8yMTE2MDEwOTE2MDIzNFowLzEtMCsGA1UEAwwkZDVjNjJhZDAt\nZTc3OC00NWIyLThiMzYtYTU4ODAxMDc5NzI3MIIBIjANBgkqhkiG9w0BAQEFAAOC\nAQ8AMIIBCgKCAQEA299GzW9qTlBZnfpoJS/DNkoKZEWaEYqfwUUJ+L+X5YVDlW4w\n7sT0r9ABn/WNLD7nRc32iSIJCpFTMdPJTHmVNyiGU/ZU6EZH6QNfSDfZwg3An0/n\nH3EIzr7yBH16JtaVShpsn+gVpH6TxCQ8YpR1EeTRJCfYElkuAxm1YzQE4vkIlhXp\nwfQFp2j0iof3b0XlqqDnV6qMOeRTc+LoK/KS3TReHFSCy+KQG6gBPC+f6nywlZ4p\n3dgBj8/EKxpyhpnC9YWiLaL/m7LSB5krhyWVsOhYrbDj6wG4WwTfvJh9WJw/MV/U\nHstoHJWg6BCC2hRDR65lTuLY5x5vjJ3O3hn2owIDAQABMA0GCSqGSIb3DQEBCwUA\nA4ICAQCmbH4fyeT3R3SlVicCquKrUClq5AHwuwVWLjcDEmD4xDXADh8wR0RIFx7v\nBATCX2hWO/VJM31bjNZC527MMlQv1vACCr7xMobE/Wmqw0yMG87yIDY91P/iNlNs\nBqz/f589Evhbk6/3vR07avSoRTGCP/s97FMX5kkZwYnVCIjWh+qxpYargIiJ+64Q\nfmWUy6tWdFFQ9r7/0PeD792lIA7ZvZUOqVZ0vhlcv9G9Gmf41pKDtaA1AIWnAi70\nIrITHEnkXVKEvd9nmbSpDVZZzoFTEnjE4Rbk+pyb+MdKN0bsxS9gn5mppHSw3uKz\ndjqBKweFwPpXBXT8a0qbCkA+nKV2g2j7/zNDCTgE2Q0IBZ6ewbDhdGZ7tMnsDTtm\n+YF7VpjS/yiyEWuKHMqUgEsKDmUoKOT/MWT7Kjqi1205dHI67fyv0y+3iJYasqfB\nk9KVxiTrs92HQEt9jEz3Z+D1FRuofh+d+exK3SCqfQyRlq+CjBTCXjZbHBbPgUzF\n1OIjFpvQtYo46gdV+xEwzUHhLBdlaO0auWFJNVj6IHRmKTotU0dEkkS6lYAYJjwk\natXNc84HFzE3B9UyB5ahtKrxlSMS+f2rCAZwEgvnBZNsY/GynfzH01AVmirV7Nc7\nXy5UG/8pIfWICSawED+wA37DZbe4C7zrTeWdp/17qVk59NxVEQ==\n-----END CERTIFICATE-----\n";
	
	/*
	 PEM header/footer and LFs restoration
	 */
	NSString* lf = @"\n";
	NSString* header = @"-----BEGIN CERTIFICATE-----";
	NSString* footer = [NSString stringWithFormat: @"%@-----END CERTIFICATE-----%@", lf, lf];

	/*
	 Go through the cert's body and split it with LFs by 64-byte blocks
	 */
	NSString* body = certificate.copy;
	certificate = header;

	while(body.length > 0)
	{
		NSUInteger nextChunkIndex = MIN(64, body.length);
		NSString* chunk = [body substringToIndex:nextChunkIndex];
		
		certificate = [certificate stringByAppendingFormat:@"%@%@", lf, chunk];
		
		body = (nextChunkIndex == body.length) ? @"" : [body substringFromIndex:nextChunkIndex];
	}
	
	certificate = [certificate stringByAppendingString:footer];
	
	return certificate;
}

+ (RSA*) createRSAWithPublicKeyData:(CFDataRef)publicKeyData privateKeyData:(CFDataRef)privateKeyData
{
	RSA* rsa = NULL;
	
	const unsigned char* bytes = (const unsigned char*)CFDataGetBytePtr(publicKeyData);
	int length = CFDataGetLength(publicKeyData);
	d2i_RSAPublicKey(&rsa, &bytes, length);
	
	bytes = (const unsigned char*)CFDataGetBytePtr(privateKeyData);
	length = CFDataGetLength(privateKeyData);
	d2i_RSAPrivateKey(&rsa, &bytes, length);
	
	return rsa;
}

@end
