//
//  ContentView.swift
//  maestrosdkTest
//
//  Created by Joseph A Bennett on 10/28/19.
//  Copyright © 2019 Joseph A Bennett. All rights reserved.
//

import SwiftUI
import CIMaestroSDK

struct ContentView: View {
	@State private var thingy	= 0
    var body: some View {
		
		VStack {
			Spacer()
			Button("Click Me", action: {

				var vitals	= [ CIMaestroVital ]()
				vitals.append(CIMaestroVital(.HeartRate, fromDevice: "dork", withValue: 73, inUnits: .BeatsPerMinute, isValid: true))
				vitals.append(CIMaestroVital(.Systolic, fromDevice: "dork", withValue: 60, inUnits: .MillimetresOfMercury, isValid: true))
				vitals.append(CIMaestroVital(.Diastolic, fromDevice: "dork", withValue: 180, inUnits: .MillimetresOfMercury, isValid: true))

				gblMaestro.submitVital(type: .BloodPressure, isFromDevice: true, atEpoch: Int(Date().timeIntervalSince1970), withVitals: vitals)
				
				/*
				vitals.append(CIMaestroVital(.Glucose, fromDevice: "dork", withValue: 282, inUnits: .MilligramsPerDecilitre, isValid: true))
				gblMaestro.submitVital(type: .BloodGlucose, isFromDevice: true, atEpoch: Int(Date().timeIntervalSince1970), withVitals: vitals)
				*/
			})
			Spacer()
		}
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
