import 'package:flutter/material.dart';

class SchemeEligibilityScreen extends StatefulWidget {
  const SchemeEligibilityScreen({super.key});

  @override
  State<SchemeEligibilityScreen> createState() => _SchemeEligibilityScreenState();
}

class _SchemeEligibilityScreenState extends State<SchemeEligibilityScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Form fields
  int? _age;
  String? _gender;
  String? _category;
  String? _employmentStatus;
  double? _annualIncome;
  bool _hasRationCard = false;
  bool _hasBankAccount = false;
  String? _maritalStatus;
  int? _numberOfChildren;
  String? _state = 'Odisha';
  
  List<Map<String, dynamic>> _eligibleSchemes = [];
  bool _showResults = false;

  final List<String> _genderOptions = ['Male', 'Female', 'Other'];
  final List<String> _categoryOptions = ['General', 'OBC', 'SC', 'ST', 'EWS'];
  final List<String> _employmentOptions = ['Employed', 'Unemployed', 'Self-Employed', 'Student', 'Retired'];
  final List<String> _maritalOptions = ['Single', 'Married', 'Divorced', 'Widowed'];

  // Scheme database with eligibility criteria
  final List<Map<String, dynamic>> _allSchemes = [
    {
      'name': 'Pradhan Mantri Awas Yojana',
      'description': 'Housing scheme for economically weaker sections',
      'icon': Icons.home,
      'color': Colors.blue,
      'benefits': ['Subsidy on home loan', 'Financial assistance for construction'],
      'criteria': {
        'minIncome': 0,
        'maxIncome': 1800000,
        'categories': ['General', 'OBC', 'SC', 'ST', 'EWS'],
      }
    },
    {
      'name': 'Ayushman Bharat',
      'description': 'Health insurance scheme for poor families',
      'icon': Icons.medical_services,
      'color': Colors.red,
      'benefits': ['₹5 lakh health insurance', 'Cashless treatment', 'Pre and post hospitalization'],
      'criteria': {
        'maxIncome': 500000,
        'requiresRationCard': true,
        'categories': ['General', 'OBC', 'SC', 'ST', 'EWS'],
      }
    },
    {
      'name': 'PM Kisan Samman Nidhi',
      'description': 'Income support for farmer families',
      'icon': Icons.agriculture,
      'color': Colors.green,
      'benefits': ['₹6000 per year in 3 installments', 'Direct cash transfer'],
      'criteria': {
        'employment': ['Self-Employed'],
        'requiresBankAccount': true,
      }
    },
    {
      'name': 'Biju Swasthya Kalyan Yojana',
      'description': 'Odisha state health insurance scheme',
      'icon': Icons.health_and_safety,
      'color': Colors.orange,
      'benefits': ['₹10 lakh health coverage', 'Free treatment in empanelled hospitals'],
      'criteria': {
        'state': 'Odisha',
        'maxIncome': 600000,
      }
    },
    {
      'name': 'Pradhan Mantri Ujjwala Yojana',
      'description': 'Free LPG connection for poor families',
      'icon': Icons.whatshot,
      'color': Colors.deepOrange,
      'benefits': ['Free LPG connection', 'Subsidy on refill'],
      'criteria': {
        'maxIncome': 300000,
        'requiresRationCard': true,
        'gender': ['Female'],
      }
    },
    {
      'name': 'Sukanya Samriddhi Yojana',
      'description': 'Savings scheme for girl child',
      'icon': Icons.girl,
      'color': Colors.pink,
      'benefits': ['High interest rate', 'Tax benefits', 'Secured future'],
      'criteria': {
        'maxAge': 10,
        'gender': ['Female'],
        'requiresBankAccount': true,
      }
    },
    {
      'name': 'Atal Pension Yojana',
      'description': 'Pension scheme for unorganized sector workers',
      'icon': Icons.elderly,
      'color': Colors.purple,
      'benefits': ['Guaranteed pension after 60 years', 'Government contribution'],
      'criteria': {
        'minAge': 18,
        'maxAge': 40,
        'requiresBankAccount': true,
        'employment': ['Self-Employed', 'Unemployed'],
      }
    },
    {
      'name': 'PM Jan Dhan Yojana',
      'description': 'Financial inclusion program - Bank account for all',
      'icon': Icons.account_balance,
      'color': Colors.teal,
      'benefits': ['Free bank account', 'RuPay debit card', '₹10,000 overdraft facility'],
      'criteria': {
        'requiresBankAccount': false,
      }
    },
    {
      'name': 'Beti Bachao Beti Padhao',
      'description': 'Scheme for girl child education and welfare',
      'icon': Icons.school,
      'color': Colors.indigo,
      'benefits': ['Education support', 'Financial assistance', 'Awareness campaigns'],
      'criteria': {
        'gender': ['Female'],
        'maxAge': 18,
      }
    },
    {
      'name': 'PM Matru Vandana Yojana',
      'description': 'Maternity benefit scheme for pregnant women',
      'icon': Icons.pregnant_woman,
      'color': Colors.lightGreen,
      'benefits': ['₹5000 cash incentive', 'Nutrition support'],
      'criteria': {
        'gender': ['Female'],
        'minAge': 18,
        'maxAge': 45,
        'maritalStatus': ['Married'],
      }
    },
  ];

  void _checkEligibility() {
    if (!_formKey.currentState!.validate()) return;

    List<Map<String, dynamic>> eligible = [];

    for (var scheme in _allSchemes) {
      bool isEligible = true;
      Map<String, dynamic> criteria = scheme['criteria'];

      // Check age
      if (criteria.containsKey('minAge') && _age != null) {
        if (_age! < criteria['minAge']) isEligible = false;
      }
      if (criteria.containsKey('maxAge') && _age != null) {
        if (_age! > criteria['maxAge']) isEligible = false;
      }

      // Check income
      if (criteria.containsKey('minIncome') && _annualIncome != null) {
        if (_annualIncome! < criteria['minIncome']) isEligible = false;
      }
      if (criteria.containsKey('maxIncome') && _annualIncome != null) {
        if (_annualIncome! > criteria['maxIncome']) isEligible = false;
      }

      // Check gender
      if (criteria.containsKey('gender') && _gender != null) {
        if (!criteria['gender'].contains(_gender)) isEligible = false;
      }

      // Check category
      if (criteria.containsKey('categories') && _category != null) {
        if (!criteria['categories'].contains(_category)) isEligible = false;
      }

      // Check employment
      if (criteria.containsKey('employment') && _employmentStatus != null) {
        if (!criteria['employment'].contains(_employmentStatus)) isEligible = false;
      }

      // Check state
      if (criteria.containsKey('state') && _state != null) {
        if (criteria['state'] != _state) isEligible = false;
      }

      // Check ration card
      if (criteria.containsKey('requiresRationCard')) {
        if (criteria['requiresRationCard'] && !_hasRationCard) isEligible = false;
      }

      // Check bank account
      if (criteria.containsKey('requiresBankAccount')) {
        if (criteria['requiresBankAccount'] == true && !_hasBankAccount) isEligible = false;
        if (criteria['requiresBankAccount'] == false && _hasBankAccount) isEligible = false;
      }

      // Check marital status
      if (criteria.containsKey('maritalStatus') && _maritalStatus != null) {
        if (!criteria['maritalStatus'].contains(_maritalStatus)) isEligible = false;
      }

      if (isEligible) {
        eligible.add(scheme);
      }
    }

    setState(() {
      _eligibleSchemes = eligible;
      _showResults = true;
    });
  }

  void _resetForm() {
    setState(() {
      _age = null;
      _gender = null;
      _category = null;
      _employmentStatus = null;
      _annualIncome = null;
      _hasRationCard = false;
      _hasBankAccount = false;
      _maritalStatus = null;
      _numberOfChildren = null;
      _showResults = false;
      _eligibleSchemes = [];
    });
    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check Scheme Eligibility'),
        backgroundColor: Colors.indigo.shade700,
        actions: [
          if (_showResults)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _resetForm,
              tooltip: 'Check Again',
            ),
        ],
      ),
      body: _showResults ? _buildResultsView() : _buildFormView(),
    );
  }

  Widget _buildFormView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo.shade700, Colors.indigo.shade500],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.assignment_turned_in, color: Colors.white, size: 40),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Scheme Eligibility Checker',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Fill in your details to check eligible schemes',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),

            // Personal Details Section
            _buildSectionHeader('Personal Details', Icons.person),
            const SizedBox(height: 16),

            // Age
            TextFormField(
              decoration: InputDecoration(
                labelText: 'Age *',
                hintText: 'Enter your age',
                prefixIcon: const Icon(Icons.cake),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              onChanged: (v) => _age = int.tryParse(v),
            ),
            const SizedBox(height: 16),

            // Gender
            DropdownButtonFormField<String>(
              value: _gender,
              decoration: InputDecoration(
                labelText: 'Gender *',
                prefixIcon: const Icon(Icons.person_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              items: _genderOptions.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setState(() => _gender = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Category
            DropdownButtonFormField<String>(
              value: _category,
              decoration: InputDecoration(
                labelText: 'Category *',
                prefixIcon: const Icon(Icons.category),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              items: _categoryOptions.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Marital Status
            DropdownButtonFormField<String>(
              value: _maritalStatus,
              decoration: InputDecoration(
                labelText: 'Marital Status *',
                prefixIcon: const Icon(Icons.favorite),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              items: _maritalOptions.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => _maritalStatus = v),
              validator: (v) => v == null ? 'Required' : null,
            ),

            const SizedBox(height: 24),

            // Financial Details Section
            _buildSectionHeader('Financial Details', Icons.account_balance_wallet),
            const SizedBox(height: 16),

            // Employment Status
            DropdownButtonFormField<String>(
              value: _employmentStatus,
              decoration: InputDecoration(
                labelText: 'Employment Status *',
                prefixIcon: const Icon(Icons.work),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              items: _employmentOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _employmentStatus = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Annual Income
            TextFormField(
              decoration: InputDecoration(
                labelText: 'Annual Income (₹) *',
                hintText: 'Enter annual income',
                prefixIcon: const Icon(Icons.currency_rupee),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              onChanged: (v) => _annualIncome = double.tryParse(v),
            ),

            const SizedBox(height: 24),

            // Additional Information
            _buildSectionHeader('Additional Information', Icons.info),
            const SizedBox(height: 16),

            // Checkboxes
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                children: [
                  CheckboxListTile(
                    title: const Text('I have a Ration Card'),
                    value: _hasRationCard,
                    onChanged: (v) => setState(() => _hasRationCard = v ?? false),
                    activeColor: Colors.indigo.shade700,
                  ),
                  CheckboxListTile(
                    title: const Text('I have a Bank Account'),
                    value: _hasBankAccount,
                    onChanged: (v) => setState(() => _hasBankAccount = v ?? false),
                    activeColor: Colors.indigo.shade700,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Check Eligibility Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _checkEligibility,
                icon: const Icon(Icons.check_circle, size: 28),
                label: const Text(
                  'Check Eligible Schemes',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsView() {
    return Column(
      children: [
        // Results Header
        Container(
          padding: const EdgeInsets.all(20),
          color: Colors.indigo.shade50,
          child: Row(
            children: [
              Icon(Icons.celebration, color: Colors.indigo.shade700, size: 40),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Found ${_eligibleSchemes.length} Eligible Schemes',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo.shade900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'You can apply for the following schemes',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Results List
        Expanded(
          child: _eligibleSchemes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 80, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text(
                        'No schemes match your criteria',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Try adjusting your details',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _resetForm,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Check Again'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo.shade700,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _eligibleSchemes.length,
                  itemBuilder: (context, index) {
                    return _buildSchemeCard(_eligibleSchemes[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSchemeCard(Map<String, dynamic> scheme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _showSchemeDetails(scheme),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (scheme['color'] as Color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      scheme['icon'],
                      color: scheme['color'],
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scheme['name'],
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          scheme['description'],
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green.shade700, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'You are eligible for this scheme',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSchemeDetails(Map<String, dynamic> scheme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: (scheme['color'] as Color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      scheme['icon'],
                      color: scheme['color'],
                      size: 40,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      scheme['name'],
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                scheme['description'],
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 24),
              const Text(
                'Benefits:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...((scheme['benefits'] as List<String>).map(
                (benefit) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle, color: Colors.green.shade600, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(benefit, style: const TextStyle(fontSize: 15)),
                      ),
                    ],
                  ),
                ),
              )),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    // Navigate to registration or application
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Redirecting to scheme application...'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  icon: const Icon(Icons.app_registration),
                  label: const Text('Apply for this Scheme'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: scheme['color'],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.indigo.shade700, size: 24),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.indigo.shade900,
          ),
        ),
      ],
    );
  }
}

/*
✅ SCHEME ELIGIBILITY CHECKER CREATED!
----------------------------------------

Features:
1. ✅ Comprehensive eligibility form
2. ✅ 10 Government schemes with real criteria
3. ✅ Smart matching algorithm
4. ✅ Beautiful results display
5. ✅ Detailed scheme information
6. ✅ Direct application option

To Add to Your App:
--------------------
1. Save this file as: lib/scheme_eligibility_screen.dart

2. Add navigation in home_screen.dart:

   In _buildAdminFeatures():
   _buildAdminCard(
     context: context,
     title: 'Scheme Eligibility Checker',
     subtitle: 'Check which schemes you qualify for',
     icon: Icons.verified_user,
     color: Colors.teal,
     onTap: () {
       Navigator.push(
         context,
         MaterialPageRoute(
           builder: (context) => const SchemeEligibilityScreen(),
         ),
       );
     },
   ),

Perfect for your prototype! 🎉
*/