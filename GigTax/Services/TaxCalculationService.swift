import Foundation

struct TaxEstimate {
    let netEarnings: Double
    let selfEmploymentTax: Double
    let federalIncomeTax: Double
    let stateTax: Double
    let totalTax: Double
    let effectiveRate: Double
    let quarterlyPayment: Double
    let seDeduction: Double
    let totalDeductions: Double
    let socialSecurityTax: Double
    let medicareTax: Double
    let additionalMedicareTax: Double
}

struct TaxCalculationService {
    static func calculateTaxes(
        totalEarnings: Double,
        totalExpenses: Double,
        mileageDeduction: Double,
        filingStatus: FilingStatus,
        state: USState,
        w2Income: Double = 0
    ) -> TaxEstimate {
        let totalDeductions = totalExpenses + mileageDeduction
        let netEarnings = max(0, totalEarnings - totalDeductions)

        // Self-employment tax
        let seTaxableAmount = netEarnings * 0.9235
        let wageBaseCap: Double = 168600
        let socialSecurityBase = min(seTaxableAmount, wageBaseCap)
        let socialSecurityTax = socialSecurityBase * 0.124
        let medicareTax = seTaxableAmount * 0.029

        let additionalMedicareThreshold: Double
        switch filingStatus {
        case .marriedFilingJointly:
            additionalMedicareThreshold = 250000
        default:
            additionalMedicareThreshold = 200000
        }
        let additionalMedicare = max(0, seTaxableAmount - additionalMedicareThreshold) * 0.009
        let selfEmploymentTax = socialSecurityTax + medicareTax + additionalMedicare
        let seDeduction = selfEmploymentTax * 0.5

        // Federal income tax
        let adjustedGrossIncome = netEarnings - seDeduction + w2Income
        let standardDeduction = getStandardDeduction(filingStatus)
        let taxableIncome = max(0, adjustedGrossIncome - standardDeduction)
        let federalIncomeTax = calculateFederalBrackets(taxableIncome: taxableIncome, filingStatus: filingStatus)

        // State tax (graduated brackets)
        let stateTax = state.calculateStateTax(taxableIncome: taxableIncome)

        let totalTax = federalIncomeTax + selfEmploymentTax + stateTax
        let effectiveRate = totalEarnings > 0 ? totalTax / totalEarnings : 0

        return TaxEstimate(
            netEarnings: netEarnings,
            selfEmploymentTax: selfEmploymentTax,
            federalIncomeTax: federalIncomeTax,
            stateTax: stateTax,
            totalTax: totalTax,
            effectiveRate: effectiveRate,
            quarterlyPayment: totalTax / 4,
            seDeduction: seDeduction,
            totalDeductions: totalDeductions,
            socialSecurityTax: socialSecurityTax,
            medicareTax: medicareTax,
            additionalMedicareTax: additionalMedicare
        )
    }

    static func getStandardDeduction(_ status: FilingStatus) -> Double {
        switch status {
        case .single, .marriedFilingSeparately: return 15700
        case .marriedFilingJointly: return 31400
        case .headOfHousehold: return 23500
        }
    }

    static func calculateFederalBrackets(taxableIncome: Double, filingStatus: FilingStatus) -> Double {
        let brackets = getBrackets(for: filingStatus)
        var tax: Double = 0
        var previousLimit: Double = 0

        for (limit, rate) in brackets {
            if taxableIncome <= previousLimit { break }
            let taxableAtRate = min(taxableIncome, limit) - previousLimit
            tax += taxableAtRate * rate
            previousLimit = limit
        }
        return tax
    }

    static func getBrackets(for status: FilingStatus) -> [(Double, Double)] {
        switch status {
        case .single:
            return [
                (11925, 0.10),
                (48475, 0.12),
                (103350, 0.22),
                (197300, 0.24),
                (250525, 0.32),
                (626350, 0.35),
                (Double.greatestFiniteMagnitude, 0.37)
            ]
        case .marriedFilingJointly:
            return [
                (23850, 0.10),
                (96950, 0.12),
                (206700, 0.22),
                (394600, 0.24),
                (501050, 0.32),
                (751600, 0.35),
                (Double.greatestFiniteMagnitude, 0.37)
            ]
        case .marriedFilingSeparately:
            return [
                (11925, 0.10),
                (48475, 0.12),
                (103350, 0.22),
                (197300, 0.24),
                (250525, 0.32),
                (375800, 0.35),
                (Double.greatestFiniteMagnitude, 0.37)
            ]
        case .headOfHousehold:
            return [
                (17000, 0.10),
                (64850, 0.12),
                (103350, 0.22),
                (197300, 0.24),
                (250500, 0.32),
                (626350, 0.35),
                (Double.greatestFiniteMagnitude, 0.37)
            ]
        }
    }

    static func calculatePerEarningSetAside(
        earningAmount: Double,
        totalEarnings: Double,
        totalExpenses: Double,
        mileageDeduction: Double,
        filingStatus: FilingStatus,
        state: USState,
        w2Income: Double = 0
    ) -> (total: Double, federal: Double, se: Double, state: Double, effectiveRate: Double) {
        let estimate = calculateTaxes(
            totalEarnings: totalEarnings,
            totalExpenses: totalExpenses,
            mileageDeduction: mileageDeduction,
            filingStatus: filingStatus,
            state: state,
            w2Income: w2Income
        )

        let rate = estimate.effectiveRate
        let total = earningAmount * rate
        let federalRate = totalEarnings > 0 ? estimate.federalIncomeTax / totalEarnings : 0
        let seRate = totalEarnings > 0 ? estimate.selfEmploymentTax / totalEarnings : 0
        let stateRate = totalEarnings > 0 ? estimate.stateTax / totalEarnings : 0

        return (
            total: total,
            federal: earningAmount * federalRate,
            se: earningAmount * seRate,
            state: earningAmount * stateRate,
            effectiveRate: rate
        )
    }
}
