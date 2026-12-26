use kube::CustomResourceExt;
use operator::nuop::manager::NuOperator;
pub fn main() {
    println!("{}", noyalib::to_string(&NuOperator::crd()).unwrap());
}
